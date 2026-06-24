{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Api.ImageProcessor (
    ImageProcessor (..),
    ImageProcessorError (..),
    newImageProcessor,
    killImageProcessor,
    withImageProcessor,
) where

import Codec.Picture (
    DynamicImage,
    PaletteCreationMethod (MedianMeanCut),
    PaletteOptions (PaletteOptions),
    convertRGB8,
    decodeJpeg,
    dynamicMap,
    imageData,
    imageHeight,
    imageWidth,
    palettize,
    saveJpgImage,
 )
import Codec.Picture.Blurhash (encodeRGB8WithConfig)
import Codec.Picture.Blurhash.Internal.Encode (EncodeConfig (EncodeConfig))
import Codec.Picture.Extra (scaleBilinear)
import Conflix.Api.Db.Models (artistId, artistSchema, extraId, extraSchema, movieId, movieSchema, packageId, packageSchema)
import Conflix.Api.Models.Image (Blurhash, Image (imageAspectRatio, imageBlurhash, imageColors, imageId), toImageColor, unsafeToBlurhash)
import Conflix.Api.Models.ImageUpload
import Conflix.Api.Repos.Common (isResourceId)
import Conflix.Api.Repos.Image
import Conflix.Common.Image
import Control.Concurrent
import Control.Exception
import Control.Monad
import Control.Monad.IO.Class
import Control.Monad.Reader
import Data.ByteString (toStrict)
import Data.Text.Encoding (decodeUtf8Lenient)
import qualified Data.Vector.Storable as V
import Hasql.Pool (Pool)

data ImageProcessor = MkImageProcessor
    { threadId :: ThreadId
    , processChan :: Chan ImageUpload
    , outputChan :: Chan (Either ImageProcessorError Image)
    }

withImageProcessor :: Pool -> FilePath -> (Image -> IO ()) -> (ImageProcessor -> IO ()) -> IO ()
withImageProcessor pool imgDir onSuccess action = do
    imgProc <- newImageProcessor pool imgDir onSuccess
    finally (action imgProc) $ killImageProcessor imgProc

newImageProcessor :: Pool -> FilePath -> (Image -> IO ()) -> IO ImageProcessor
newImageProcessor pool imgDir onSuccess = do
    inChan <- newChan
    outChan <- newChan
    threadId <- forkIO $ runReaderT processImage (IPEnv pool imgDir inChan outChan onSuccess)
    return $ MkImageProcessor threadId inChan outChan

killImageProcessor :: ImageProcessor -> IO ()
killImageProcessor (MkImageProcessor tId _ _) = killThread tId

data ImageProcessorError = ResourceNotFound ImageUploadTarget | ImageDecodingError String | OtherError String

data ImageProcessorEnv = IPEnv
    { dbPool :: Pool
    , imgDir :: FilePath
    , inChan :: Chan ImageUpload
    , outChan :: Chan (Either ImageProcessorError Image)
    , onStatDone :: Image -> IO ()
    }

processImage :: ReaderT ImageProcessorEnv IO ()
processImage = do
    ImageUpload{..} <- (liftIO . readChan) =<< asks inChan
    exists <- withDb_ $ case resourceType of
        Artist -> isResourceId artistSchema artistId resourceId
        Movie -> isResourceId movieSchema movieId resourceId
        Extra -> isResourceId extraSchema extraId resourceId
        Package -> isResourceId packageSchema packageId resourceId
    unless exists $ do
        replyErr (ResourceNotFound resourceType) >> processImage

    case decodeJpeg (toStrict image) of
        Left err -> replyErr (ImageDecodingError err) >> processImage
        Right dynimg -> do
            img <- withDb_ (newImage imageType)
            let imgId = imageId img
            destDir <- asks imgDir
            let out = imagePath destDir imgId Original
            merr <- liftIO $ try @SomeException $ saveJpgImage 100 out dynimg
            case merr of
                Left err -> do
                    replyErr (OtherError $ show err)
                    withDb_ (deleteImage imgId)
                    processImage
                Right _ -> do
                    replySuccess img
                    let img' = computeStats img dynimg
                    onSuccess_ <- asks onStatDone
                    withDb_ (updateImage img') >>= (liftIO . onSuccess_)
                    processImage
  where
    -- TODO: Handle failure
    withDb_ = withReaderT dbPool
    reply e = asks outChan >>= \o -> liftIO $ writeChan o e
    replySuccess e = reply $ Right e
    replyErr e = reply $ Left e

computeStats :: Image -> DynamicImage -> Image
computeStats img dynimg =
    img
        { imageBlurhash = blurhash
        , imageColors = Just palette
        , imageAspectRatio = Just aspectRatio
        }
  where
    aspectRatio :: Double =
        dynamicMap
            (\i -> fromIntegral (imageWidth i) / fromIntegral (imageHeight i))
            dynimg
    blurhash = computeBlurhash dynimg aspectRatio
    palette =
        fmap toImageColor $
            V.toList $
                imageData $
                    snd $
                        palettize (PaletteOptions MedianMeanCut True 5) (convertRGB8 dynimg)

computeBlurhash :: DynamicImage -> Double -> Maybe Blurhash
computeBlurhash dImg ratio = case encodeRGB8WithConfig config scaledDown of
    Left _ -> Nothing
    Right lbs -> Just $ unsafeToBlurhash $ decodeUtf8Lenient $ toStrict lbs
  where
    img = convertRGB8 dImg
    scaledDown =
        let newHeight = 100
            newWidth = imageWidth img `div` (imageHeight img `div` newHeight)
         in scaleBilinear newWidth newHeight img
    config = EncodeConfig (componentCount (*)) (componentCount (/))
    baseCount = 4 :: Int
    componentCount op = max 1 $ min (round (fromIntegral baseCount `op` ratio)) baseCount
