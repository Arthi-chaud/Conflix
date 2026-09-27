module Conflix.Scanner.Tasks.Scan (scanTask) where

import qualified Conflix.Api.Client.Requests.Registration as Registration
import Conflix.Scanner.FilePath
import qualified Conflix.Scanner.FilePath as FilePath
import Conflix.Scanner.Metadata as M
import Conflix.Scanner.Path (PathMatchers (..), parseMetadata)
import Conflix.Scanner.Path.GlobMatcher
import Conflix.Scanner.Resources.Api.Dto
import Conflix.Scanner.Resources.Api.Type
import Conflix.Scanner.Resources.Ffmpeg.Type (Ffmpeg)
import Conflix.Scanner.Resources.FileSystem.Type
import qualified Conflix.Scanner.Resources.FileSystem.Type as FS
import Conflix.Scanner.Resources.JobProgress.Type
import Conflix.Scanner.Resources.JobRunner.Type (JobRunner (addToQueue))
import Conflix.Scanner.Resources.Logger.Type
import Conflix.Scanner.RootVideoDir
import Conflix.Scanner.Tasks.Type
import Conflix.Scanner.VideoProcessor.Process (processVideo)
import Conflix.Scanner.VideoProcessor.Type (VideoProcessorJobRunnerResource)
import Control.Monad
import Control.Monad.Extra (whenJust, whenJustM)
import Control.Monad.Reader
import Data.Either
import Data.Functor
import Data.Functor.Identity
import Data.Maybe (catMaybes, fromMaybe)
import qualified Data.Text as T
import Lens.Micro
import System.FilePath.Glob (match)
import System.IO.Unsafe (unsafePerformIO)
import System.OsPath
import qualified System.OsPath as OsPath
import Prelude hiding (FilePath)

scanTask ::
    (Monad m) =>
    -- | Directory to scan
    FilePath ->
    PathMatchers ->
    -- | Root dir
    RootVideoDir ->
    Logger m ->
    FileSystem m ->
    Api m ->
    Ffmpeg m ->
    VideoProcessorJobRunnerResource m ->
    Task m
scanTask dataPath pm rootDir runLog fs api ffmpeg jrunner = mkTask "Scan" $ \jobProgressHandle -> do
    jobProgressHandle (processedCount ?~ 0)
    let jobProgress = JobProgress jobProgressHandle
    runReaderT (collectAndPush dataPath) $ ScanState runLog fs api rootDir pm jrunner ffmpeg jobProgress

data ScanState m = ScanState
    { logger :: Logger m
    , fileSystem :: FileSystem m
    , api :: Api m
    , rootVideoDir :: RootVideoDir
    , pathMatchers :: PathMatchers
    , videoProcessor :: VideoProcessorJobRunnerResource m
    , ffmpeg :: Ffmpeg m
    , progress :: JobProgress m
    }

type Scan m = ReaderT (ScanState m) m

collectAndPush :: (Monad m) => FilePath -> Scan m ()
collectAndPush dataPath = do
    (files, dirs) <- dirContent dataPath
    unless (any isDotIgnoreFile files) $ do
        st <- ask
        let pm = st.pathMatchers
        filesToScan <- lift (filterUnscannedFiles st.api (filterOutIgnoredFiles files pm))
        fileMetadatas <- fmap catMaybes $ forM filesToScan $ \absoluteFilePath -> do
            let relativeFilePath = FilePath.makeRelative st.rootVideoDir.toFilePath absoluteFilePath
            case liftA2 (,) (FilePath.toText relativeFilePath) (FilePath.toText absoluteFilePath) of
                Left err -> Nothing <$ lift (logFilePathToTextFailure st.logger absoluteFilePath err)
                Right (relativeFilePathTxt, absoluteFilePathTxt) -> do
                    case parseMetadata pm.pathSpecs relativeFilePathTxt of
                        Just metadata ->
                            -- NOTE: we store absolute paths in api
                            Just (set filePath (pure absoluteFilePathTxt) metadata)
                                <$ lift (logParseSuccess st.logger relativeFilePathTxt)
                        Nothing -> Nothing <$ lift (logParseFail st.logger relativeFilePathTxt)

        let (images, videos) = toEitherMetadata fileMetadatas
        forM_ videos $ \videoMetadata -> do
            let metadata = either M.Movie M.Extra videoMetadata
            whenJust (toRegistrationDto metadata) $ \dto -> do
                whenJustM (lift $ st.api.submitMetadata dto) $ \response -> do
                    lift $ logScanSuccess st.logger videoMetadata
                    lift $ st.progress.update (processedCount %~ fmap succ)
                    lift $ addToQueue st.videoProcessor $ processVideo st.api st.ffmpeg st.logger videoMetadata response.videoId response.fileId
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
                    lift $ st.progress.update (processedCount %~ fmap succ)
            Left img -> do
                let Identity pName = img ^. (package . M.name)
                    Identity aName = img ^. (package . artistName)
                whenJustM (lift $ st.api.getArtistIdByName aName) $ \aId ->
                    whenJustM (lift $ st.api.getPackageIdByName aId pName) $ \pId -> do
                        let dto = imageMetadataToImageUploadDto img pId
                        lift $ st.api.submitImage dto
                        lift $ st.progress.update (processedCount %~ fmap succ)
  where
    logParseSuccess logger fileName = logger.logMessage LogTrace "Extracted metadata successfully" ["file" .= fileName]
    logParseFail logger fileName = logger.logMessage LogTrace "Failed to extract metadata" ["file" .= fileName]
    logScanSuccess logger videoMetadata =
        logger.logMessage LogInfo "File scanned successfully" $
            either
                (\m -> ["movie" .= runIdentity (m ^. M.name)])
                (\e -> ["extra" .= runIdentity (e ^. M.name)])
                videoMetadata

filterOutIgnoredFiles :: [FilePath] -> PathMatchers -> [FilePath]
filterOutIgnoredFiles files pm =
    let resStrs =
            foldr
                (\glob -> filter (not . match glob.pattern_))
                filePathsTxts
                ignoreGlobs
     in rights (FilePath.fromText . T.pack <$> resStrs)
  where
    filePathsTxts = T.unpack <$> rights (FilePath.toText <$> files)
    ignoreGlobs = filter ((== IgnorePath) . (.type_)) pm.globs

filterUnscannedFiles :: (Monad m) => Api m -> [FilePath] -> m [FilePath]
filterUnscannedFiles api paths = do
    let pathsTxt = snd $ partitionEithers (FilePath.toText <$> paths')
    unknownPathsTxt <- fromMaybe [] <$> api.filterUnknownPaths pathsTxt
    let unknownPaths = snd $ partitionEithers (FilePath.fromText <$> unknownPathsTxt)
    unknownPaths' <- paths''
    return (unknownPaths ++ unknownPaths')
  where
    (paths', rest) = splitAt 25 paths
    paths'' = case rest of
        [] -> pure []
        _ -> filterUnscannedFiles api rest

isDotIgnoreFile :: FilePath -> Bool
isDotIgnoreFile fp =
    takeFileName fp.toOsPath
        -- NOTE: filepath v1.4 does not provide unsafeEncodeUtf
        == unsafePerformIO (OsPath.encodeUtf ".ignore")

-- | Items in fst are files, items in snd are dirs
dirContent :: (Monad m) => FilePath -> Scan m ([FilePath], [FilePath])
dirContent dataPath = do
    fs <- asks fileSystem
    lift $
        fs.getDirContent dataPath >>= \entries -> fmap (partitionEithers . catMaybes) $
            forM entries $
                \entry ->
                    let fullPath = withOsPath (</> entry.toOsPath) dataPath
                     in fs.getFileType fullPath <&> \case
                            Just FS.File -> Just $ Left fullPath
                            Just FS.Dir -> Just $ Right fullPath
                            _ -> Nothing
