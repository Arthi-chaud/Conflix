module Conflix.Api.ImageProcessor (
    ImageProcessor (..),
    ImageProcessorError (..),
    newImageProcessor,
    killImageProcessor,
    withImageProcessor,
) where

import Codec.Picture (saveJpgImage)
import Codec.Picture.Jpg (decodeJpeg)
import Conflix.Api.Db.Models (artistId, artistSchema, extraId, extraSchema, movieId, movieSchema, packageId, packageSchema)
import Conflix.Api.Models.Image (Image (imageId))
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
                    -- TODO: compute stats
                    processImage
  where
    -- TODO: Handle failure
    withDb_ = withReaderT dbPool
    reply e = asks outChan >>= \o -> liftIO $ writeChan o e
    replySuccess e = reply $ Right e
    replyErr e = reply $ Left e
