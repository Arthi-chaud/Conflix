module Conflix.Scanner.Path.PathSpec.Type (
    PathSpec,
    PathSpec_ (..),
    PathSpecType (..),
    PathSpecAst (..),
    PathSpecMetadata (..),
    DirectoryPathSpecType (..),
    FilePathSpecType (..),
    mkPathSpec,
) where

import Conflix.Scanner.Path.Internal (EnvVarName)
import qualified Data.Text as T

data FilePathSpecType
    = MoviePath
    | ExtraPath
    | ArtistAvatarPath
    | PackagePosterPath
    | PackageBannerPath
    deriving stock (Eq, Show)

data DirectoryPathSpecType
    = PackagePath
    deriving stock (Eq, Show)

data PathSpecType
    = Directory DirectoryPathSpecType
    | File FilePathSpecType
    deriving stock (Eq, Show)

data PathSpecAst
    = Optional !PathSpecAst
    | LibraryRoot
    | Metadata !PathSpecMetadata
    | DirSlash
    | Literal !T.Text
    | And !PathSpecAst !PathSpecAst
    deriving stock (Eq)

instance Show PathSpecAst where
    show = \case
        Optional a -> "(" ++ show a ++ ")?"
        LibraryRoot -> "<LibraryRoot>"
        DirSlash -> "/"
        Metadata m -> "<" ++ show m ++ ">"
        Literal a -> T.unpack a
        And a b -> show a ++ show b

data PathSpecMetadata
    = PackageYear
    | PackageArtist
    | PackageName
    | MovieArtist
    | MovieName
    | -- | If movies are standalone, will be used as parent package's year
      MovieYear
    | ExtraArtist
    | ExtraName
    | ExtraType
    | ExtraIndex
    | AvatarArtist
    deriving stock (Eq, Show, Bounded, Enum)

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
