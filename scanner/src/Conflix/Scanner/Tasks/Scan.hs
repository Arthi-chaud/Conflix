module Conflix.Scanner.Tasks.Scan (scanTask) where

import Conflix.Scanner.Metadata
import Conflix.Scanner.Path (PathMatchers (..), parseMetadata)
import Conflix.Scanner.Path.GlobMatcher
import Conflix.Scanner.Resources.Api.Dto
import Conflix.Scanner.Resources.Api.Type
import Conflix.Scanner.Resources.FileSystem.Type
import Conflix.Scanner.Resources.JobProgress.Type
import Conflix.Scanner.Resources.JobRunner.Type (JobRunner (addToQueue))
import Conflix.Scanner.Resources.Logger.Type
import Conflix.Scanner.Tasks.Type
import Conflix.Scanner.Thumbnail.ExtractChaptersThumbnails (extractChaptersThumbnails)
import Conflix.Scanner.Thumbnail.ExtractThumbnail (extractThumbnail)
import Conflix.Scanner.Thumbnail.Type
import Control.Monad
import Control.Monad.Extra (whenJust, whenJustM)
import Control.Monad.Reader
import Control.Monad.Writer
import Data.Either
import Data.Functor
import Data.Maybe (catMaybes)
import qualified Data.Text as T
import Data.UUID
import Lens.Micro
import System.FilePath
import System.FilePath.Glob (match)

scanTask ::
    (Monad m) =>
    FilePath ->
    PathMatchers ->
    Logger m ->
    FileSystem m ->
    Api m ->
    ThumbnailJobRunnerResource m ->
    Task m
scanTask dataPath pm runLog fs api jrunner = mkTask "Scan" $ \jobProgressHandle -> do
    let jobProgress = JobProgress jobProgressHandle
    images <- fmap snd $ runWriterT $ runReaderT (collectAndPush dataPath) $ ScanState runLog fs api pm jrunner jobProgress
    -- TODO: Push images to API
    return ()

data ScanState m = ScanState
    { logger :: Logger m
    , fileSystem :: FileSystem m
    , api :: Api m
    , pathMatchers :: PathMatchers
    , thumbnailJobs :: ThumbnailJobRunnerResource m
    , progress :: JobProgress m
    }

type Scan m =
    ReaderT
        (ScanState m)
        ( WriterT
            [Metadata] -- NOTE: we push images after the video files, to make sure artist/pacage exists in API
            m
        )

collectAndPush :: (Monad m) => FilePath -> Scan m ()
collectAndPush dataPath = do
    (files, dirs) <- dirContent dataPath
    unless (any isDotIgnoreFile files) $ do
        st <- ask
        let pm = st.pathMatchers
        forM_ (filterOutIgnoredFiles files pm) $ \strFilename -> do
            let fileName = T.pack strFilename
            case parseMetadata pm.pathSpecs fileName of
                Nothing -> lift $ lift $ st.logger.logMessage LogTrace "Failed to extract metadata" ["file" .= takeFileName strFilename]
                Just metadata -> case metadata of
                    Avatar _ -> lift $ tell [metadata]
                    Image _ -> lift $ tell [metadata]
                    _ -> do
                        lift $ lift $ st.logger.logMessage LogTrace "Extracted metadata successfully" ["file" .= takeFileName strFilename]
                        whenJust (toRegistrationDto metadata) $ \dto -> do
                            whenJustM (lift $ lift $ st.api.submitMetadata dto) $ \response -> do
                                lift $ do
                                    lift $ st.logger.logMessage LogInfo "File scanned successfully" ["file" .= takeFileName strFilename]
                                    lift $ st.progress.update (processedCount %~ fmap (+ 1))
                                queueThumbnailJobs metadata response.videoId fileName
        forM_ dirs collectAndPush

filterOutIgnoredFiles :: [FilePath] -> PathMatchers -> [FilePath]
filterOutIgnoredFiles files pm =
    foldr
        (\glob -> filter (not . match glob.pattern_))
        files
        ignoreGlobs
  where
    ignoreGlobs = filter ((== IgnorePath) . (.type_)) pm.globs

isDotIgnoreFile :: FilePath -> Bool
isDotIgnoreFile = (== ".ignore") . takeFileName

-- | Items in fst are files, items in snd are dirs
dirContent :: (Monad m) => FilePath -> Scan m ([FilePath], [FilePath])
dirContent dataPath = do
    fs <- asks fileSystem
    lift $
        lift $
            fs.getDirContent dataPath >>= \entries -> fmap (partitionEithers . catMaybes) $
                forM entries $
                    \entry ->
                        let fullPath = dataPath </> entry
                         in fs.getFileType fullPath <&> \case
                                Just File -> Just $ Left fullPath
                                Just Dir -> Just $ Right fullPath
                                _ -> Nothing

queueThumbnailJobs :: (Monad m) => Metadata -> UUID -> T.Text -> Scan m ()
queueThumbnailJobs metadata videoId filePath = do
    st <- ask
    case metadata of
        -- TODO:
        (Extra e) -> lift $ lift $ addToQueue st.thumbnailJobs extractThumbnail
        (Movie m) -> lift $ lift $ do
            addToQueue st.thumbnailJobs extractThumbnail
            addToQueue st.thumbnailJobs extractChaptersThumbnails
        _ -> pure ()
