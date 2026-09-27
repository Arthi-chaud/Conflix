{-# LANGUAGE MultiWayIf #-}

module Conflix.Scanner.VideoProcessor.Process (processVideo) where

import qualified Conflix.Api.Client.Requests.Chapter as Chapter
import Conflix.Api.Client.Requests.Image (ImageType (..))
import qualified Conflix.Api.Client.Requests.Image as Image
import Conflix.Api.Client.Requests.VideoStats (VideoQuality (..))
import qualified Conflix.Api.Client.Requests.VideoStats as VideoStats
import Conflix.Scanner.Job (Job (Job))
import Conflix.Scanner.Metadata
import Conflix.Scanner.Resources.Api.Type
import Conflix.Scanner.Resources.Ffmpeg.Type
import Conflix.Scanner.Resources.Logger.Type
import Conflix.Scanner.VideoProcessor.Type
import Control.Monad
import Control.Monad.Extra (whenJust, whenJustM)
import Control.Monad.Identity (Identity (runIdentity))
import Data.Either (isLeft)
import Data.List (find)
import qualified Data.Text as T
import Data.UUID
import FFProbe as FF
import qualified FFProbe.Data.Chapter as FFC
import qualified FFProbe.Data.Format as FFF
import qualified FFProbe.Data.Stream as FFS

-- | The name of the task doesn't really say what processing is.
-- It does the following:
--
-- - Invoke ffprobe to get info about a file (stats + chapters)
-- - If the video is a movie, POST chapters to api
-- - For each chapter, extract a thumbnail and POST it
-- - POST the video's thumbnail
processVideo ::
    (Monad m) =>
    Api m ->
    Ffmpeg m ->
    Logger m ->
    EitherVideoMetadata ->
    -- | Video ID
    UUID ->
    -- | File ID
    UUID ->
    VideoProcessorTask m
processVideo api ffmpeg logger metadata videoId fileId = Job "Process video file" $ \_ -> do
    let videoFilePath = runIdentity $ either (._filePath) (._filePath) metadata
        videoFileName = T.takeWhileEnd (/= '/') videoFilePath
        isMovie = isLeft metadata
    mffData <- ffmpeg.runFfprobe videoFilePath
    whenJust mffData $ \ffData -> do
        let stats = getStats ffData
        api.submitVideoFileStats fileId stats
            >>= logStatsPostOutcome logger videoFileName
        whenJustM (ffmpeg.extractThumbnail videoFilePath (0, stats.duration)) $ \thumbnail ->
            api.submitImage
                ( Image.Dto
                    { targetId = videoId
                    , targetType = either (const Image.Movie) (const Image.Extra) metadata
                    , sourceFile = Image.Bytes thumbnail
                    , imageType = Thumbnail
                    }
                )
        when isMovie $ forM_ (chapters ffData) $ \chapter -> do
            let chapterTitle = maybe "Unknown Chapter" T.pack $ FFC.title chapter
            let dto = Chapter.Dto{name = chapterTitle, startTime = floor $ FFC.startTime chapter, endTime = floor $ FFC.endTime chapter, movieId = videoId}
            api.submitChapter dto >>= \case
                Nothing -> logChapterCreationFailure chapterTitle logger
                Just chapterId -> do
                    logChapterCreationSuccess chapterTitle logger
                    whenJustM
                        ( ffmpeg.extractThumbnail
                            videoFilePath
                            (floor $ FFC.startTime chapter, floor $ FFC.endTime chapter)
                        )
                        $ \thumbnail -> do
                            api.submitImage
                                ( Image.Dto
                                    { targetId = chapterId
                                    , targetType = Image.Chapter
                                    , sourceFile = Image.Bytes thumbnail
                                    , imageType = Thumbnail
                                    }
                                )

getStats :: FFProbeData -> VideoStats.Dto
getStats ffData = VideoStats.Dto{..}
  where
    duration = floor $ FFF.duration $ FF.format ffData
    quality =
        firstVideoStream >>= FFS.height >>= \w ->
            if
                | w >= 7680 -> Just K8
                | w >= 2160 -> Just K4
                | w >= 1440 -> Just K2
                | w >= 1080 -> Just P1080
                | w >= 720 -> Just P720
                | w >= 576 -> Just P576
                | w >= 480 -> Just P480
                | w >= 360 -> Just P360
                | w >= 240 -> Just P240
                | otherwise -> Nothing
    firstVideoStream =
        find
            (\s -> FFS.streamType s == FFS.VideoStream)
            (FF.streams ffData)

logStatsPostOutcome :: Logger m -> T.Text -> Bool -> m ()
logStatsPostOutcome logger fp = \case
    True -> logger.logMessage LogInfo "Submitted file stats" ["file" .= fp]
    False -> logger.logMessage LogAttention "Failed to submit file stats" ["file" .= fp]

logChapterCreationFailure :: T.Text -> Logger m -> m ()
logChapterCreationFailure chapterName logger = logger.logMessage LogAttention "Failed to save chapter" ["chapter" .= chapterName]

logChapterCreationSuccess :: T.Text -> Logger m -> m ()
logChapterCreationSuccess chapterName logger = logger.logMessage LogInfo "Saved chapter" ["chapter" .= chapterName]

-- TODO: Use opencv to get better thumbnails
