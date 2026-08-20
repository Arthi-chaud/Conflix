module Conflix.Scanner.Tasks.Scan (scanTask) where

import Conflix.Scanner.Metadata
import Conflix.Scanner.Path (PathMatchers (..), parseMetadata)
import Conflix.Scanner.Path.GlobMatcher
import Conflix.Scanner.Resources.Api.Dto
import Conflix.Scanner.Resources.Api.Type
import Conflix.Scanner.Resources.FileSystem.Type
import Conflix.Scanner.Resources.JobProgress.Type
import Conflix.Scanner.Resources.Logger.Type
import Conflix.Scanner.Tasks.Type
import Conflix.Scanner.Thumbnail.Type
import Control.Monad
import Control.Monad.Extra (whenJust, whenJustM)
import Control.Monad.Reader
import Data.Either
import Data.Functor
import Data.Functor.Identity
import Data.List.Extra (dropPrefix)
import Data.Maybe (catMaybes, fromMaybe)
import qualified Data.Text as T
import Data.UUID
import Lens.Micro
import System.FilePath
import System.FilePath.Glob (match)

scanTask ::
    (Monad m) =>
    -- | Directory to scan
    FilePath ->
    PathMatchers ->
    -- | Root dir
    FilePath ->
    Logger m ->
    FileSystem m ->
    Api m ->
    ThumbnailJobRunnerResource m ->
    Task m
scanTask dataPath pm rootDir runLog fs api jrunner = mkTask "Scan" $ \jobProgressHandle -> do
    let jobProgress = JobProgress jobProgressHandle
    runReaderT (collectAndPush dataPath) $ ScanState runLog fs api rootDir pm jrunner jobProgress

data ScanState m = ScanState
    { logger :: Logger m
    , fileSystem :: FileSystem m
    , api :: Api m
    , rootVideoDir :: FilePath
    , pathMatchers :: PathMatchers
    , _thumbnailJobs :: ThumbnailJobRunnerResource m
    , progress :: JobProgress m
    }

type Scan m = ReaderT (ScanState m) m

collectAndPush :: (Monad m) => FilePath -> Scan m ()
collectAndPush dataPath = do
    (files, dirs) <- dirContent dataPath
    -- TODO: Filter out files that are already in DB
    unless (any isDotIgnoreFile files) $ do
        st <- ask
        let pm = st.pathMatchers

        fileMetadatas <- fmap catMaybes $ forM (filterOutIgnoredFiles files pm) $ \strFilename -> do
            let fileName = dropPrefix "/" $ dropPrefix st.rootVideoDir strFilename
            case parseMetadata pm.pathSpecs (T.pack fileName) of
                Just metadata -> do
                    lift $ st.logger.logMessage LogTrace "Extracted metadata successfully" ["file" .= takeFileName fileName]
                    return $ Just (set filePath (pure $ T.pack strFilename) metadata)
                Nothing -> do
                    lift $ st.logger.logMessage LogTrace "Failed to extract metadata" ["file" .= takeFileName fileName]
                    return Nothing

        let (images, videos) = toEitherMetadata fileMetadatas
        forM_ videos $ \videoMetadata -> do
            let metadata = either Movie Extra videoMetadata
            whenJust (toRegistrationDto metadata) $ \dto -> do
                whenJustM (lift $ st.api.submitMetadata dto) $ \response -> do
                    lift $ do
                        st.logger.logMessage LogInfo "File scanned successfully" $
                            either
                                (\m -> ["movie" .= runIdentity (m ^. name)])
                                (\e -> ["extra" .= runIdentity (e ^. name)])
                                videoMetadata
                        st.progress.update (processedCount %~ fmap (+ 1) . Just . fromMaybe 0)
                    queueThumbnailJobs metadata response.videoId (runIdentity $ metadata ^. filePath)
        forM_ dirs collectAndPush
        -- NOTE: We process images after the files and subdirs of the cwd.
        -- This is because we need to make sure that the resource related to the image (artist/package)
        -- exists on the API's side.
        -- WARN: This approach could be problematic if the image is in a different file tree than the resource's
        forM_ images $ \case
            Right avatr -> do
                let Identity aName = avatr ^. artistName
                whenJustM (lift $ st.api.getArtistIdByName aName) $ \aId -> do
                    let dto = avatarMetadataToImageUploadDto avatr aId
                    lift $ st.api.submitImage dto
            Left img -> do
                let Identity pName = img ^. (package . name)
                    Identity aName = img ^. (package . artistName)
                whenJustM (lift $ st.api.getArtistIdByName aName) $ \aId ->
                    whenJustM (lift $ st.api.getPackageIdByName aId pName) $ \pId -> do
                        let dto = imageMetadataToImageUploadDto img pId
                        lift $ st.api.submitImage dto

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
        fs.getDirContent dataPath >>= \entries -> fmap (partitionEithers . catMaybes) $
            forM entries $
                \entry ->
                    let fullPath = dataPath </> entry
                     in fs.getFileType fullPath <&> \case
                            Just File -> Just $ Left fullPath
                            Just Dir -> Just $ Right fullPath
                            _ -> Nothing

queueThumbnailJobs :: (Monad m) => Metadata -> UUID -> T.Text -> Scan m ()
queueThumbnailJobs _metadata _videoId _filePath = pure ()

-- st <- ask
-- case metadata of
--     -- TODO:
--     (Extra e) -> lift $ addToQueue st.thumbnailJobs extractThumbnail
--     (Movie m) -> lift $ do
--         addToQueue st.thumbnailJobs extractThumbnail
--         addToQueue st.thumbnailJobs extractChaptersThumbnails
--     _ -> pure ()
