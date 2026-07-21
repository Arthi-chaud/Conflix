module Conflix.Scanner.Path.MetadataParser.PathSpec.Type (
    PathSpec (..),
    PathSpecType (..),
    PathSpecAst (..),
    mkPathSpec,
) where

import Conflix.Scanner.Path.Internal (EnvVarName)
import Conflix.Scanner.Path.MetadataParser.CatchGroup
import qualified Data.Text as T

data PathSpecType
    = PackagePath
    | MoviePath
    | ExtraPath
    | ArtistImagePath
    | PackagePosterPath
    | PackageBannerPath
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

data PathSpec = PathSpec
    { envVar :: EnvVarName
    , type_ :: PathSpecType
    , ast :: PathSpecAst
    }
    deriving stock (Eq, Show)

mkPathSpec :: EnvVarName -> PathSpecType -> PathSpecAst -> PathSpec
mkPathSpec = PathSpec
