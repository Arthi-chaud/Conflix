module Conflix.Scanner.Resources.FileSystem.Type (FileSystem (..), FileType (..)) where

data FileType = Dir | File deriving (Eq, Show)

data FileSystem m = FileSystem
    { getFileType :: FilePath -> m (Maybe FileType)
    , getDirContent :: FilePath -> m [FilePath]
    }
