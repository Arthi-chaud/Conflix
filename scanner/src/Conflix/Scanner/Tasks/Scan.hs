module Conflix.Scanner.Tasks.Scan (scanTask) where

import Conflix.Scanner.Path (PathMatchers (..), parseMetadata)
import Conflix.Scanner.Path.GlobMatcher
import Conflix.Scanner.Resources.Api.Type
import Conflix.Scanner.Resources.FileSystem.Type
import Conflix.Scanner.Resources.Logger.Type
import Conflix.Scanner.Resources.ProgressUpdate.Type
import Conflix.Scanner.Tasks.Progress (processedCount)
import Conflix.Scanner.Tasks.Type
import Control.Monad
import Control.Monad.Reader
import Data.Either
import Data.Functor
import Data.Maybe (catMaybes)
import qualified Data.Text as T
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
    Task m
scanTask dataPath pm runLog fs api = Task "Scan" (runReaderT (action dataPath) . ScanState runLog fs api pm)

data ScanState m = ScanState
    { logger :: Logger m
    , fileSystem :: FileSystem m
    , api :: Api m
    , pathMatchers :: PathMatchers
    , progress :: ProgressUpdate m
    }

type Scan m = ReaderT (ScanState m) m

action :: (Monad m) => FilePath -> Scan m ()
action dataPath = do
    (files, dirs) <- dirContent dataPath
    unless (any isDotIgnoreFile files) $ do
        st <- ask
        let pm = st.pathMatchers
        forM_ (filterOutIgnoredFiles files pm) $ \file -> do
            case parseMetadata pm.pathSpecs (T.pack file) of
                Nothing -> lift $ st.logger.logMessage LogTrace "Failed to extract metadata" ["file" .= takeFileName file]
                Just metadata -> lift $ do
                    st.logger.logMessage LogTrace "Extracted metadata successfully" ["file" .= takeFileName file]
                    st.api.submitMetadata metadata
                    st.logger.logMessage LogInfo "File scanned successfully" ["file" .= takeFileName file]
                    st.progress.update (processedCount %~ fmap (+ 1))
        forM_ dirs action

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

-- Utils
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
