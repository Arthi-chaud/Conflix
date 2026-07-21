module Conflix.Scanner.Path.MetadataParser.PathSpec.Type (
    PathSpec,
    PathSpec_ (..),
    PathSpecType (..),
    PathSpecAst (..),
    DirectoryPathSpecType (..),
    FilePathSpecType (..),
    mkPathSpec,
) where

import Conflix.Scanner.Path.Internal (EnvVarName)
import Conflix.Scanner.Path.MetadataParser.CatchGroup
import qualified Data.Text as T

data FilePathSpecType
    = MoviePath
    | ExtraPath
    | ArtistImagePath
    | PackagePosterPath
    | PackageBannerPath
    deriving (Eq, Show)

data DirectoryPathSpecType
    = PackagePath
    deriving (Eq, Show)

data PathSpecType
    = Directory DirectoryPathSpecType
    | File FilePathSpecType
    deriving (Eq, Show)

data PathSpecAst
    = Optional !PathSpecAst
    | LibraryRoot
    | CatchGroup !CatchGroup
    | DirSlash
    | Literal !T.Text
    | And !PathSpecAst !PathSpecAst
    deriving stock (Eq, Show)

instance Semigroup PathSpecAst where
    (<>) = And

data PathSpec_ ty = PathSpec_
    { envVar :: EnvVarName
    , type_ :: ty
    , ast :: PathSpecAst
    }
    deriving stock (Eq, Show)

type PathSpec = PathSpec_ PathSpecType

mkPathSpec :: EnvVarName -> PathSpecType -> PathSpecAst -> PathSpec
mkPathSpec = PathSpec_
