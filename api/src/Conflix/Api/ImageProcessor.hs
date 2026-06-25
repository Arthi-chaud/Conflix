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
    Pixel (pixelAt),
    PixelRGB8 (PixelRGB8),
    convertRGB8,
    decodeJpeg,
    dynamicMap,
    imageHeight,
    imageWidth,
    palettize,
    saveJpgImage,
 )
import Codec.Picture.Blurhash (encodeRGB8WithConfig)
import Codec.Picture.Blurhash.Internal.Encode (EncodeConfig (EncodeConfig))
import Codec.Picture.Extra (scaleBilinear)
import Conflix.Api.Db.Models (
    artistId,
    artistImagePk,
    artistSchema,
    extraId,
    extraSchema,
    extraThumbnailPk,
    movieId,
    movieSchema,
    movieThumbnailPk,
    packageBannerPk,
    packageId,
    packagePosterPk,
    packageSchema,
 )
import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Image (Blurhash, Image (imageAspectRatio, imageBlurhash, imageColors), ImageColor, ImageType (..), toImageColor, unsafeToBlurhash)
import Conflix.Api.Models.ImageUpload
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Repos.Common (isResourceId, update)
import Conflix.Api.Repos.Image
import Conflix.Common.Image
import Control.Concurrent
import Control.Exception
import Control.Monad
import Control.Monad.IO.Class
import Control.Monad.Reader
import Data.Bits
import Data.ByteString (toStrict)
import Data.Text.Encoding (decodeUtf8Lenient)
import Data.Word (Word32)
import Hasql.Pool (Pool)
import Rel8 (lit, nullify)

data ImageProcessor = MkImageProcessor
    { threadId :: ThreadId
    , processChan :: Chan ImageUpload
    , outputChan :: Chan (Either ImageProcessorError Image)
    }

withImageProcessor :: Pool -> FilePath -> (ImageProcessor -> IO ()) -> IO ()
withImageProcessor pool imgDir action = do
    imgProc <- newImageProcessor pool imgDir
    finally (action imgProc) $ killImageProcessor imgProc

newImageProcessor :: Pool -> FilePath -> IO ImageProcessor
newImageProcessor pool imgDir = do
    inChan <- newChan
    outChan <- newChan
    threadId <- forkIO $ runReaderT processImage (IPEnv pool imgDir inChan outChan)
    return $ MkImageProcessor threadId inChan outChan

killImageProcessor :: ImageProcessor -> IO ()
killImageProcessor (MkImageProcessor tId _ _) = killThread tId

data ImageProcessorError = ResourceNotFound ImageUploadTarget | ImageDecodingError String | OtherError String

data ImageProcessorEnv = IPEnv
    { dbPool :: Pool
    , imgDir :: FilePath
    , inChan :: Chan ImageUpload
    , outChan :: Chan (Either ImageProcessorError Image)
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
    -- TODO: Remove image if it exists
    case decodeJpeg (toStrict image) of
        Left err -> replyErr (ImageDecodingError err) >> processImage
        Right dynimg -> do
            img <- withDb_ (newImage imageType)
            destDir <- asks imgDir
            let imgId = Db.imageId img
                imgPk = Db.imagePk img
                imgModel = toModel img
                out = imagePath destDir imgId Original
            eitherImg <- liftIO $ try @SomeException $ do
                createImageDir destDir imgId
                saveJpgImage 100 out dynimg
            case eitherImg of
                Left err -> do
                    replyErr (OtherError $ show err)
                    withDb_ (deleteImage imgId)
                    processImage
                Right _ -> do
                    let imgPkRel = nullify $ lit imgPk
                    withDb_ $ case (resourceType, imageType) of
                        (Artist, _) -> update artistSchema artistId (\a -> a{artistImagePk = imgPkRel}) resourceId
                        (Extra, _) -> update extraSchema extraId (\e -> e{extraThumbnailPk = imgPkRel}) resourceId
                        (Movie, _) -> update movieSchema movieId (\e -> e{movieThumbnailPk = imgPkRel}) resourceId
                        (Package, Banner) -> update packageSchema packageId (\a -> a{packageBannerPk = imgPkRel}) resourceId
                        (Package, Poster) -> update packageSchema packageId (\a -> a{packagePosterPk = imgPkRel}) resourceId
                        (Package, _) -> pure () -- dead code
                    replySuccess imgModel
                    let img' = computeStats imgModel dynimg
                    void $ withDb_ (updateImage img')
                    processImage
  where
    withDb_ action = ReaderT $ \env ->
        runReaderT action (dbPool env) `onException` runReaderT processImage env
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
        let paltt = snd $ palettize (PaletteOptions MedianMeanCut True 5) (convertRGB8 dynimg)
         in [rgb8ToImageColor (pixelAt paltt x 0) | x <- [0 .. imageWidth paltt - 1]]

rgb8ToImageColor :: PixelRGB8 -> ImageColor
rgb8ToImageColor (PixelRGB8 r g b) = toImageColor ((fromIntegral r `shiftL` 16 .|. fromIntegral g `shiftL` 8 .|. fromIntegral b) :: Word32)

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
