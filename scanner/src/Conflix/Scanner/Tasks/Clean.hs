module Conflix.Scanner.Tasks.Clean (cleanTask) where

import qualified Conflix.Api.Client.Models.Page as ApiClient
import qualified Conflix.Api.Client.Requests.File as ApiClient
import Conflix.Scanner.FilePath (logTextToFilePathFailure)
import qualified Conflix.Scanner.FilePath as FilePath
import Conflix.Scanner.Job (processedCount)
import Conflix.Scanner.Resources.Api.Type
import Conflix.Scanner.Resources.FileSystem.Type
import Conflix.Scanner.Resources.Logger.Type
import Conflix.Scanner.RootVideoDir (RootVideoDir, isInRootVideoDir)
import Conflix.Scanner.Tasks.Type
import Control.Monad
import Lens.Micro

cleanTask ::
    (Monad m) =>
    RootVideoDir ->
    Api m ->
    FileSystem m ->
    Logger m ->
    Task m
cleanTask rootDir api fs logger = mkTask "Clean" $ \updateProgress -> do
    updateProgress (processedCount ?~ 0)
    foreachRegisteredFile api $ \file -> case FilePath.fromText file.path of
        Left err -> logTextToFilePathFailure logger file.path err
        Right filePath
            | not (isInRootVideoDir filePath rootDir) -> logFileOutsideRootWarning file.path
            | otherwise -> do
                fileDoesExist <- fs.fileExists filePath
                unless fileDoesExist $ do
                    api.deleteFile file.uuid
                    logDeletion file.path
                    updateProgress (processedCount %~ fmap succ)
    api.runHousekeeping
  where
    logDeletion fp = logger.logMessage LogInfo "Deleting file from api" ["file" .= fp]
    logFileOutsideRootWarning fp = logger.logMessage LogAttention "Ignoring file outside root dir" ["file" .= fp]

foreachRegisteredFile :: (Monad m) => Api m -> (ApiClient.File -> m ()) -> m ()
foreachRegisteredFile api action = go 0
  where
    go pageIdx = do
        files <- api.getFiles (ApiClient.Page pageIdx)
        forM_ files action
        unless (null files) $ go (pageIdx + 1)
