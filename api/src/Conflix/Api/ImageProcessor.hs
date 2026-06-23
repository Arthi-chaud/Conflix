module Conflix.Api.ImageProcessor (
    ImageProcessor (..),
    newImageProcessor,
    killImageProcessor,
    withImageProcessor,
) where

import Conflix.Api.Models.Image
import Conflix.Api.Models.ImageUpload (ImageUpload)
import Control.Concurrent
import Control.Exception
import Hasql.Pool (Pool)

data ImageProcessor = MkImageProcessor
    { threadId :: ThreadId
    , processChan :: Chan ImageUpload
    , otputChan :: Chan Image
    }

withImageProcessor :: Pool -> (Image -> IO ()) -> (ImageProcessor -> IO ()) -> IO ()
withImageProcessor pool onSuccess action = do
    imgProc <- newImageProcessor pool onSuccess
    finally (action imgProc) $ killImageProcessor imgProc

newImageProcessor :: Pool -> (Image -> IO ()) -> IO ImageProcessor
newImageProcessor pool onSuccess = do
    inChan <- newChan
    outChan <- newChan
    threadId <- forkIO $ processImage pool inChan outChan onSuccess
    return $ MkImageProcessor threadId inChan outChan

killImageProcessor :: ImageProcessor -> IO ()
killImageProcessor (MkImageProcessor tId _ _) = do
    killThread tId

processImage :: Pool -> Chan ImageUpload -> Chan Image -> (Image -> IO ()) -> IO ()
processImage pool inChan outChan onSuccess = do
    img <- readChan inChan
    processImage pool inChan outChan onSuccess
