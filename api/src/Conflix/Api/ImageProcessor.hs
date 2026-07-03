{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Api.ImageProcessor (
    ImageProcessorHandle (..),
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
import Conflix.Api.Db.Class
import Conflix.Api.Db.Lock
import Conflix.Api.Db.Models
import qualified Conflix.Api.Db.Models.Chapter as DbChapter
import qualified Conflix.Api.Db.Models.Extra as DbExtra
import qualified Conflix.Api.Db.Models.Movie as DbMovie
import Conflix.Api.Models.Image as Model
import Conflix.Api.Models.ImageUpload
import qualified Conflix.Api.Models.ImageUpload as ImageTarget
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
import Data.Text as T
import Data.Text.Encoding (decodeUtf8Lenient)
import Data.Word (Word32)
import Hasql.Pool (Pool)
import Rel8 (lit, nullify)

data ImageProcessorHandle = MkImageProcessorHandle
    { threadId :: ThreadId
    , processChan :: Chan ImageUpload
    , outputChan :: Chan (Either ImageProcessorError Model.Image)
    }

withImageProcessor :: RunLogger () -> Pool -> DbLock -> FilePath -> (ImageProcessorHandle -> IO ()) -> IO ()
withImageProcessor runLog pool lock imgDir action = do
    imgProc <- newImageProcessor runLog pool lock imgDir
    finally (action imgProc) $ killImageProcessor imgProc

newImageProcessor :: RunLogger () -> Pool -> DbLock -> FilePath -> IO ImageProcessorHandle
newImageProcessor runLog pool lock imgDir = do
    inChan <- newChan
    outChan <- newChan
    let go = runReaderT (runProcessor processImage) (MkImageProcessorState pool lock imgDir inChan outChan runLog) `finally` go
    threadId <- forkIO go
    return $ MkImageProcessorHandle threadId inChan outChan

killImageProcessor :: ImageProcessorHandle -> IO ()
killImageProcessor (MkImageProcessorHandle tId _ _) = killThread tId

data ImageProcessorError
    = ResourceNotFound ImageUploadTarget
    | ImageDecodingError Text
    | OtherError Text

data ImageProcessorState = MkImageProcessorState
    { dbPool :: Pool
    , dbLock :: DbLock
    , imgDir :: FilePath
    , inChan :: Chan ImageUpload
    , outChan :: Chan (Either ImageProcessorError Model.Image)
    , runLog :: RunLogger ()
    }

newtype ImageProcessor a = MkImageProcessor {runProcessor :: ReaderT ImageProcessorState IO a}
    deriving newtype (Functor, Applicative, Monad, MonadIO)

instance MonadReader ImageProcessorState ImageProcessor where
    ask = MkImageProcessor ask
    local f (MkImageProcessor action) = MkImageProcessor $ local f action

instance MonadDb ImageProcessor where
    withDb stmt = do
        MkImageProcessorState{dbPool, runLog} <- ask
        eRes <- liftIO $ runStatement dbPool stmt
        case eRes of
            Right res -> pure res
            Left err -> do
                liftIO $ runLog $ logAttention "An error occured with the DB when processing image" $ object ["error" .= show err]
                throw $ MkDbError $ show err

instance MonadLockDb ImageProcessor where
    withLockedDb (MkImageProcessor m) = do
        s@MkImageProcessorState{..} <- ask
        liftIO $
            bracket_
                (closeDbLock dbLock)
                (openDbLock dbLock)
                (runReaderT m s)

processImage :: ImageProcessor ()
processImage = do
    MkImageProcessorState{..} <- ask
    runLog_ $ logTrace_ "Start decoding image"
    ImageUpload{..} <- liftIO $ readChan inChan
    exists <- case resourceType of
        ImageTarget.Artist -> isResourceId artistSchema (.uuid) resourceId
        ImageTarget.Movie -> isResourceId movieSchema (.uuid) resourceId
        ImageTarget.Extra -> isResourceId extraSchema (.uuid) resourceId
        ImageTarget.Package -> isResourceId packageSchema (.uuid) resourceId
        ImageTarget.Chapter -> isResourceId chapterSchema (.uuid) resourceId
    if not exists
        then do
            runLog_ $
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
                runLog_ $ logAttention "Failed to decode image" $ object ["error" .= err]
                replyErr (ImageDecodingError $ T.pack err)
            Right dynimg -> withLockedDb $ do
                runLog_ $ logTrace_ "Image decoded"
                img <- newImage imageType
                let destDir = imgDir
                let imgModel = toModel img
                    out = imagePath destDir img.uuid Original
                eitherImg <- liftIO $ try @SomeException $ do
                    createImageDir destDir img.uuid
                    saveJpgImage 100 out dynimg
                case eitherImg of
                    Left err -> do
                        runLog_ $ logTrace "Failed to persist image" $ object ["error" .= show err]
                        replyErr (OtherError $ T.pack $ show err)
                        deleteImage img.uuid
                    Right _ -> do
                        runLog_ $ logTrace_ "Image persisted on the disk"
                        let imgPkRel = nullify $ lit img.pk
                        case (resourceType, imageType) of
                            (ImageTarget.Artist, _) -> update artistSchema (.uuid) (\a -> a{imagePk = imgPkRel}) resourceId
                            (ImageTarget.Extra, _) -> update extraSchema (.uuid) (\e -> e{DbExtra.thumbnailPk = imgPkRel}) resourceId
                            (ImageTarget.Movie, _) -> update movieSchema (.uuid) (\m -> m{DbMovie.thumbnailPk = imgPkRel}) resourceId
                            (ImageTarget.Chapter, _) -> update chapterSchema (.uuid) (\m -> m{DbChapter.thumbnailPk = imgPkRel}) resourceId
                            (ImageTarget.Package, Banner) -> update packageSchema (.uuid) (\a -> a{bannerPk = imgPkRel}) resourceId
                            (ImageTarget.Package, Poster) -> update packageSchema (.uuid) (\a -> a{posterPk = imgPkRel}) resourceId
                            (ImageTarget.Package, _) -> error "The impossible happened"
                        replySuccess imgModel
                        let img' = computeStats imgModel dynimg
                        void (updateImage img')
                        runLog_ $ logTrace_ "Image attached to resource"
  where
    runLog_ action = do
        MkImageProcessorState{runLog} <- ask
        liftIO $ runLog action
    reply msg = do
        MkImageProcessorState{outChan} <- ask
        liftIO $ writeChan outChan msg
    replySuccess e = reply $ Right e
    replyErr e = reply $ Left e

computeStats :: Model.Image -> DynamicImage -> Model.Image
computeStats img dynimg =
    img
        { Model.blurhash = blurhash
        , Model.colors = Just palette
        , Model.aspectRatio = Just aspectRatio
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
rgb8ToImageColor (PixelRGB8 r g b) =
    toImageColor
        ((fromIntegral r `shiftL` 16 .|. fromIntegral g `shiftL` 8 .|. fromIntegral b) :: Word32)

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
