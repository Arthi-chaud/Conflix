module Conflix.Scanner.VideoProcessor.Process (processVideo) where

import Conflix.Scanner.Job (Job (Job))
import Conflix.Scanner.Metadata
import Conflix.Scanner.VideoProcessor.Type
import Data.UUID

-- | The name of the task doesn't really say what processing is.
-- It does the following:
--
-- - Invoke ffprobe to get info about a file (stats + chapters)
-- - If the video is a movie, POST chapters to api
-- - For each chapter, extract a thumbnail and POST it
-- - POST the video's thumbnail
processVideo :: (Applicative m) => EitherVideoMetadata -> UUID -> VideoProcessorTask m
processVideo _ _ = Job "Process video file" $ \_ -> do
    -- TODO: invoke ffprobe, get output
    -- TODO: get stats, POST to API
    -- TODO: Get thumbnail, POST it
    -- TODO: when movie, process chapters from ffprobe
    pure ()

-- TODO: Use opencv to get better thumbnails
