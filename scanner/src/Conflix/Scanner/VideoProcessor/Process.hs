module Conflix.Scanner.VideoProcessor.Process (processVideo) where

import Conflix.Scanner.Job (Job (Job))
import Conflix.Scanner.Metadata
import Conflix.Scanner.Resources.Ffmpeg.Type
import Conflix.Scanner.VideoProcessor.Type
import Control.Monad.Extra (whenJust)
import Control.Monad.Identity (Identity (runIdentity))
import Data.UUID

-- | The name of the task doesn't really say what processing is.
-- It does the following:
--
-- - Invoke ffprobe to get info about a file (stats + chapters)
-- - If the video is a movie, POST chapters to api
-- - For each chapter, extract a thumbnail and POST it
-- - POST the video's thumbnail
processVideo ::
    (Monad m) =>
    Ffmpeg m ->
    EitherVideoMetadata ->
    -- | Video ID
    UUID ->
    -- | File ID
    UUID ->
    VideoProcessorTask m
processVideo ffmpeg metadata videoId fileId = Job "Process video file" $ \_ -> do
    mffData <- ffmpeg.runFfprobe (runIdentity $ either (._filePath) (._filePath) metadata)
    whenJust mffData $ \ffData -> do
        -- TODO: get stats, POST to API
        -- TODO: Get thumbnail, POST it
        -- TODO: when movie, process chapters from ffprobe
        pure ()

-- TODO: Use opencv to get better thumbnails
