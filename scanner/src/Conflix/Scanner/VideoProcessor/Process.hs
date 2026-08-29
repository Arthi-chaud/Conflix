module Conflix.Scanner.VideoProcessor.Process (processVideo) where

import Conflix.Scanner.Job (Job (Job))
import Conflix.Scanner.VideoProcessor.Type (VideoProcessorTask)
import Control.Applicative (Alternative)

-- | The name of the task doesn't really say what processing is.
-- It does the following:
--
-- - Invoke ffprobe to get info about a file (stats + chapters)
-- - If the video is a movie, POST chapters to api
-- - For each chapter, extract a thumbnail and POST it
-- - POST the video's thumbnail
processVideo :: (Alternative m) => VideoProcessorTask m
processVideo = Job "Process video file" $ \_ -> pure ()

-- TODO: Use opencv to get better thumbnails
