module Conflix.Scanner.FilePath (
    FilePath,
    fromOsPath,
    toOsPath,
    withOsPath,
    fileName,
) where

import qualified System.OsPath as OsPath
import Prelude hiding (FilePath)

newtype FilePath = FilePath {toOsPath :: OsPath.OsPath}

fromOsPath :: OsPath.OsPath -> FilePath
fromOsPath = FilePath

{-# INLINE withOsPath #-}
withOsPath :: (OsPath.OsPath -> OsPath.OsPath) -> FilePath -> FilePath
withOsPath f = FilePath . f . toOsPath

-- | Get the name of the file, with extension
{-# INLINE fileName #-}
fileName :: FilePath -> FilePath
fileName = FilePath . OsPath.takeFileName . toOsPath
