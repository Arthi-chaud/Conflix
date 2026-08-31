module Conflix.Scanner.Resources.FileSystem.IO (fileSystemIO) where

import Conflix.Scanner.Resources.FileSystem.Type
import Control.Exception (catch)
import System.Directory (doesDirectoryExist, doesFileExist, listDirectory)

fileSystemIO :: FileSystem IO
fileSystemIO = FileSystem getFileType_ getDirContent_ fileExists_

getDirContent_ :: FilePath -> IO [FilePath]
getDirContent_ fp =
    catch @IOError
        (listDirectory fp)
        (const $ pure [])

getFileType_ :: FilePath -> IO (Maybe FileType)
getFileType_ fp = do
    isFile <- catch @IOError (doesFileExist fp) (const $ pure False)
    isDir <- catch @IOError (doesDirectoryExist fp) (const $ pure False)
    pure $ case (isFile, isDir) of
        (True, _) -> Just File
        (_, True) -> Just Dir
        _ -> Nothing

fileExists_ :: FilePath -> IO Bool
fileExists_ fp = catch @IOError (doesFileExist fp) (const $ pure False)
