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
    decodeImage,
    dynamicMap,
    imageHeight,
    imageWidth,
    palettize,
 )
import Codec.Picture.Blurhash (encodeRGB8WithConfig)
import Codec.Picture.Blurhash.Internal.Encode (EncodeConfig (EncodeConfig))
import Codec.Picture.Extra (scaleBilinear)
import qualified Codec.Picture.WebP as WebP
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
import Conflix.Api.Repos.File (createFile, deleteFile)
import Conflix.Api.Repos.Image
import Conflix.Common.Image
import Conflix.Common.Logger
import Control.Concurrent
import Control.Exception
import Control.Monad
import Control.Monad.Except
import Control.Monad.Reader
import Data.Bits
import qualified Data.ByteString as BS
import qualified Data.Text as T
import Data.Text.Encoding (decodeUtf8Lenient)
import Data.Word (Word32)
import Hasql.Pool (Pool)
import Rel8 (lit, nullify)

data ImageProcessorHandle = MkImageProcessorHandle
    { threadId :: ThreadId
    , processChan :: Chan ImageUpload
    , outputChan :: Chan (Either ImageProcessorError Model.Image)
    }

withImageProcessor :: Logger -> Pool -> DbLock -> FilePath -> (ImageProcessorHandle -> IO ()) -> IO ()
withImageProcessor runLog pool lock imgDir action = do
    imgProc <- newImageProcessor runLog pool lock imgDir
    finally (action imgProc) $ killImageProcessor imgProc

newImageProcessor :: Logger -> Pool -> DbLock -> FilePath -> IO ImageProcessorHandle
newImageProcessor runLog pool lock imgDir = do
    inChan <- newChan
    outChan <- newChan
    let go =
            ( do
                upload <- readChan inChan
                res <- runReaderT (runExceptT $ runProcessor $ processImage upload) (MkImageProcessorState pool lock imgDir runLog)
                writeChan outChan res
            )
                `finally` go
    threadId <- forkIO go
    return $ MkImageProcessorHandle threadId inChan outChan

killImageProcessor :: ImageProcessorHandle -> IO ()
killImageProcessor (MkImageProcessorHandle tId _ _) = killThread tId

data ImageProcessorError
    = ResourceNotFound ImageUploadTarget
    | FilePathAlreadyUsed T.Text
    | ImageDecodingError T.Text
    | OtherError T.Text

data ImageProcessorState = MkImageProcessorState
    { dbPool :: Pool
    , dbLock :: DbLock
    , imgDir :: FilePath
    , logger :: Logger
    }

newtype ImageProcessor a = MkImageProcessor {runProcessor :: ExceptT ImageProcessorError (ReaderT ImageProcessorState IO) a}
    deriving newtype (Functor, Applicative, Monad, MonadIO)

instance MonadLog ImageProcessor where
    logMessage lvl txt extraData = do
        MkImageProcessorState{logger} <- ask
        liftIO $ logger lvl txt extraData

instance MonadReader ImageProcessorState ImageProcessor where
    ask = MkImageProcessor ask
    local f (MkImageProcessor action) = MkImageProcessor $ local f action

instance MonadDb ImageProcessor where
    withDb stmt = do
        MkImageProcessorState{dbPool} <- ask
        eRes <- liftIO $ runStatement dbPool stmt
        case eRes of
            Right res -> pure res
            Left err -> do
                logAttention "An error occured with the DB when processing image" ["error" .= show err]
                throw $ MkDbError $ show err

instance MonadLockDb ImageProcessor where
    withLockedDb (MkImageProcessor (ExceptT m)) = MkImageProcessor $ ExceptT $ do
        s@MkImageProcessorState{..} <- ask
        liftIO $
            bracket_
                (closeDbLock dbLock)
                (openDbLock dbLock)
                (runReaderT m s)

instance MonadError ImageProcessorError ImageProcessor where
    throwError e = MkImageProcessor $ throwError e
    catchError (MkImageProcessor action) f = MkImageProcessor $ catchError action (runProcessor . f)

processImage :: ImageUpload -> ImageProcessor Model.Image
processImage ImageUpload{..} = do
    MkImageProcessorState{..} <- ask
    logTrace_ "Start decoding image"

    exists <- case resourceType of
        ImageTarget.Artist -> isResourceId artistSchema (.uuid) resourceId
        ImageTarget.Movie -> isResourceId movieSchema (.uuid) resourceId
        ImageTarget.Extra -> isResourceId extraSchema (.uuid) resourceId
        ImageTarget.Package -> isResourceId packageSchema (.uuid) resourceId
        ImageTarget.Chapter -> isResourceId chapterSchema (.uuid) resourceId
    unless exists $ do
        logAttention
            "Could not find resource to link image to"
            [ "resource_id" .= resourceId
            , "resource_type" .= show resourceType
            ]
        throwError (ResourceNotFound resourceType)

    fileRow <- case filePath of
        Nothing -> pure Nothing
        Just fp -> do
            mfile <- createFile fp Nothing Nothing
            case mfile of
                Nothing -> throwError (FilePathAlreadyUsed fp)
                Just file -> pure $ Just file

    dynimg <- case decodeImage (BS.toStrict image) of
        -- TODO: Remove previous image if any
        Left err -> do
            logAttention "Failed to decode image" ["error" .= err]
            maybe (pure ()) (deleteFile . (.uuid)) fileRow
            throwError (ImageDecodingError $ T.pack err)
        Right dynimg -> pure dynimg

    withLockedDb $ do
        logTrace_ "Image decoded"
        img <- newImage imageType ((.pk) <$> fileRow)
        let destDir = imgDir
        let imgModel = toModel img
            out = imagePath destDir img.uuid Original
        mErr <- fmap (either Just (const Nothing)) <$> liftIO $ try @SomeException $ do
            createImageDir destDir img.uuid
            BS.writeFile out $ WebP.encodeRgb8 100 (convertRGB8 dynimg)
        case mErr of
            Nothing -> pure ()
            Just err -> do
                logTrace "Failed to persist image" ["error" .= show err]
                deleteImage img.uuid
                maybe (pure ()) (deleteFile . (.uuid)) fileRow
                throwError (OtherError $ T.pack $ show err)
        logTrace_ "Image persisted on the disk"
        let imgPkRel = nullify $ lit img.pk
        case (resourceType, imageType) of
            (ImageTarget.Artist, _) -> update artistSchema (.uuid) (\a -> a{imagePk = imgPkRel}) resourceId
            (ImageTarget.Extra, _) -> update extraSchema (.uuid) (\e -> e{DbExtra.thumbnailPk = imgPkRel}) resourceId
            (ImageTarget.Movie, _) -> update movieSchema (.uuid) (\m -> m{DbMovie.thumbnailPk = imgPkRel}) resourceId
            (ImageTarget.Chapter, _) -> update chapterSchema (.uuid) (\m -> m{DbChapter.thumbnailPk = imgPkRel}) resourceId
            (ImageTarget.Package, Banner) -> update packageSchema (.uuid) (\a -> a{bannerPk = imgPkRel}) resourceId
            (ImageTarget.Package, Poster) -> update packageSchema (.uuid) (\a -> a{posterPk = imgPkRel}) resourceId
            (ImageTarget.Package, Logo) -> update packageSchema (.uuid) (\a -> a{logoPk = imgPkRel}) resourceId
            (ImageTarget.Package, Backdrop) -> update packageSchema (.uuid) (\a -> a{backdropPk = imgPkRel}) resourceId
            (ImageTarget.Package, _) -> error "The impossible happened"
        let img' = computeStats imgModel dynimg
        void (updateImage img')
        logTrace_ "Image attached to resource"
        return imgModel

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
    Right lbs -> Just $ unsafeToBlurhash $ decodeUtf8Lenient $ BS.toStrict lbs
  where
    img = convertRGB8 dImg
    scaledDown =
        let newHeight = 100
            newWidth = imageWidth img `div` (imageHeight img `div` newHeight)
         in scaleBilinear newWidth newHeight img
    config = EncodeConfig (componentCount (*)) (componentCount (/))
    baseCount = 4 :: Int
    componentCount op = max 1 $ min (round (fromIntegral baseCount `op` ratio)) baseCount
