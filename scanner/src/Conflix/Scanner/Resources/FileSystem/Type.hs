module Conflix.Scanner.Resources.FileSystem.Type (FileSystem (..), FileType (..), fileSystemNoop) where

data FileType = Dir | File deriving (Eq, Show)

data FileSystem m = FileSystem
    { getFileType :: FilePath -> m (Maybe FileType)
    , getDirContent :: FilePath -> m [FilePath]
    }

fileSystemNoop :: (Applicative m) => FileSystem m
fileSystemNoop = FileSystem (const $ pure Nothing) (const $ pure [])
