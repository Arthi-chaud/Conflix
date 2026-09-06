module Conflix.Scanner.Resources.FileSystem.Type (FileSystem (..), FileType (..), fileSystemNoop) where

import Conflix.Scanner.FilePath
import Prelude hiding (FilePath)

data FileType = Dir | File deriving stock (Eq, Show)

data FileSystem m = FileSystem
    { getFileType :: FilePath -> m (Maybe FileType)
    , getDirContent :: FilePath -> m [FilePath]
    , fileExists :: FilePath -> m Bool
    }

fileSystemNoop :: (Applicative m) => FileSystem m
fileSystemNoop = FileSystem (const $ pure Nothing) (const $ pure []) (const $ pure False)
