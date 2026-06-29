{-# LANGUAGE OverloadedStrings #-}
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
import Conflix.Common.Logger
import Control.Concurrent
import Control.Exception
import Control.Monad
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

withImageProcessor :: RunLogger () -> Pool -> FilePath -> (ImageProcessor -> IO ()) -> IO ()
withImageProcessor runLog pool imgDir action = do
    imgProc <- newImageProcessor runLog pool imgDir
    finally (action imgProc) $ killImageProcessor imgProc

newImageProcessor :: RunLogger () -> Pool -> FilePath -> IO ImageProcessor
newImageProcessor runLog pool imgDir = do
    inChan <- newChan
    outChan <- newChan
    let go = processImage (IPEnv pool imgDir inChan outChan runLog) `finally` go
    threadId <- forkIO go
    return $ MkImageProcessor threadId inChan outChan

killImageProcessor :: ImageProcessor -> IO ()
killImageProcessor (MkImageProcessor tId _ _) = killThread tId

data ImageProcessorError
    = ResourceNotFound ImageUploadTarget
    | ImageDecodingError String
    | OtherError String

data ImageProcessorEnv = IPEnv
    { dbPool :: Pool
    , imgDir :: FilePath
    , inChan :: Chan ImageUpload
    , outChan :: Chan (Either ImageProcessorError Image)
    , runLog :: RunLogger ()
    }

processImage :: ImageProcessorEnv -> IO ()
processImage IPEnv{..} = do
    runLog $ logTrace_ "Start decoding image"
    ImageUpload{..} <- readChan inChan
    exists <- withDb_ $ case resourceType of
        Artist -> isResourceId artistSchema artistId resourceId
        Movie -> isResourceId movieSchema movieId resourceId
        Extra -> isResourceId extraSchema extraId resourceId
        Package -> isResourceId packageSchema packageId resourceId
    if not exists
        then do
            runLog $
                logAttention
                    "Could not find resource to link image to"
                    ( object
                        [ "resource_id" .= resourceId
                        , "resource_type" .= show resourceType
                        ]
                    )
            replyErr (ResourceNotFound resourceType)
        else case decodeJpeg (toStrict image) of
            -- TODO: Remove previous image if any
            Left err -> do
                runLog $ logAttention "Failed to decode image" $ object ["error" .= err]
                replyErr (ImageDecodingError err)
            Right dynimg -> do
                runLog $ logTrace_ "Image decoded"
                img <- withDb_ (newImage imageType)
                let destDir = imgDir
                let imgId = Db.imageId img
                    imgPk = Db.imagePk img
                    imgModel = toModel img
                    out = imagePath destDir imgId Original
                eitherImg <- try @SomeException $ do
                    createImageDir destDir imgId
                    saveJpgImage 100 out dynimg
                case eitherImg of
                    Left err -> do
                        runLog $ logTrace "Failed to persist image" $ object ["error" .= show err]
                        replyErr (OtherError $ show err)
                        withDb_ (deleteImage imgId)
                    Right _ -> do
                        runLog $ logTrace_ "Image persisted on the disk"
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
                        runLog $ logTrace_ "Image attached to resource"
  where
    withDb_ :: ReaderT Pool m a -> m a
    withDb_ action = runReaderT action dbPool
    reply = writeChan outChan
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
