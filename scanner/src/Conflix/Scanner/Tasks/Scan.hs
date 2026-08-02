module Conflix.Scanner.Tasks.Scan (scanTask) where

import Conflix.Scanner.Resources.Api.Type
import Conflix.Scanner.Resources.FileSystem.Type
import Conflix.Scanner.Resources.Logger.Type
import Conflix.Scanner.Tasks.Type
import Control.Monad
import Control.Monad.Reader
import Data.Either
import Data.Functor
import Data.Maybe (catMaybes)
import System.FilePath

scanTask :: (Monad m) => FilePath -> Logger m -> FileSystem m -> Api m -> Task m
scanTask dataPath runLog fs api = Task "Scan" (runReaderT (action dataPath) . ScanState runLog fs api)

data ScanState m = ScanState
    { logger :: Logger m
    , fileSystem :: FileSystem m
    , api :: Api m
    , updateProgress :: TaskProgress -> IO ()
    }

action :: (Monad m) => FilePath -> ReaderT (ScanState m) m ()
action dataPath = do
    (files, dirs) <- dirContent dataPath
    -- TODO: Filter out files that match glob
    -- TODO: Abort when .ignore is found
    -- TODO: Process each file
    forM_ dirs action

-- Utils
dirContent :: (Monad m) => FilePath -> ReaderT (ScanState m) m ([FilePath], [FilePath])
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
