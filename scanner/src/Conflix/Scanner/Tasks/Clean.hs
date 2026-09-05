module Conflix.Scanner.Tasks.Clean (cleanTask) where

import Conflix.Scanner.Job (processedCount)
import Conflix.Scanner.Resources.Api.Dto
import Conflix.Scanner.Resources.Api.Type
import Conflix.Scanner.Resources.FileSystem.Type
import Conflix.Scanner.Resources.Logger.Type
import Conflix.Scanner.RootVideoDir (RootVideoDir)
import Conflix.Scanner.Tasks.Type
import Control.Monad
import Data.List (isSuffixOf)
import qualified Data.Text as T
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
    foreachRegisteredFile api $ \file ->
        if not (fileIsInRoot file.path)
            then logFileOutsideRootWarning file.path
            else do
                fileDoesExist <- fs.fileExists (T.unpack file.path)
                unless fileDoesExist $ do
                    api.deleteFile file.uuid
                    logDeletion file.path
                    updateProgress (processedCount %~ fmap succ)
  where
    rootDirWithSlash = T.pack $ if "/" `isSuffixOf` rootDir then rootDir else rootDir ++ "/"
    logDeletion fp = logger.logMessage LogInfo "Deleting file from api" ["file" .= fp]
    fileIsInRoot fp = rootDirWithSlash `T.isPrefixOf` fp
    logFileOutsideRootWarning fp = logger.logMessage LogAttention "Ignoring file outside root dir" ["file" .= fp]

foreachRegisteredFile :: (Monad m) => Api m -> (File -> m ()) -> m ()
foreachRegisteredFile api action = go 0
  where
    go pageIdx = do
        files <- api.getFiles (Page pageIdx)
        forM_ files action
        unless (null files) $ go (pageIdx + 1)
