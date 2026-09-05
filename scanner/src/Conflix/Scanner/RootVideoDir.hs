module Conflix.Scanner.RootVideoDir (
    RootVideoDir,
    toFilePath,
    fromFilePath,
    isInRootVideoDir,
) where

import Conflix.Scanner.FilePath
import qualified System.OsPath as OsPath
import Prelude hiding (FilePath)

newtype RootVideoDir = RootVideoDir {toFilePath :: FilePath}

fromFilePath :: FilePath -> RootVideoDir
fromFilePath fp =
    RootVideoDir $
        if OsPath.hasTrailingPathSeparator fp.toOsPath
            then fp
            else withOsPath OsPath.addTrailingPathSeparator fp

isInRootVideoDir :: FilePath -> RootVideoDir -> Bool
isInRootVideoDir fp (RootVideoDir rootDir) =
    OsPath.makeRelative rootDir.toOsPath fp.toOsPath /= fp.toOsPath
