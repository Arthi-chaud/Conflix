{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Movie (
    Movie (..),
    MovieType (..),
    MovieInclude (..),
    MovieSortingKey (..),
    MovieFilter (..),
) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Db.Models.Movie (MovieType (..))
import Conflix.Api.Models.Artist
import Conflix.Api.Models.File
import Conflix.Api.Models.Image (Image)
import Conflix.Api.Models.Includeable
import Conflix.Api.Models.Internal.Enum (StrEnum (toString))
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.Package
import Data.Swagger (ToSchema (..))
import Data.Swagger.Schema ()
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics
import qualified Rel8

data Movie = Movie
    { uuid :: UUID
    , name :: T.Text
    , movieType :: MovieType
    , registeredAt :: UTCTime
    , thumbnail :: Includeable (Maybe Image)
    , package :: Includeable Package
    , artist :: Includeable Artist
    , file :: Includeable File
    }
    deriving stock (Generic)

instance StrEnum MovieType where
    toString = \case
        Concert -> "concert"
        Documentary -> "documentary"
        RealMovie -> "movie"
        OtherMovieType -> "other"

$(deriveEnumSerialiser ''MovieType)
$(deriveEnumParser ''MovieType)
$(deriveRecordSerialiser ''Movie "movie")

data MovieInclude = MovieThumbnail | MoviePackage | MovieArtist | MovieFile deriving stock (Eq, Ord, Bounded, Enum)
instance StrEnum MovieInclude where
    toString = \case
        MovieThumbnail -> "thumbnail"
        MoviePackage -> "package"
        MovieArtist -> "artist"
        MovieFile -> "file"
$(deriveEnumParser ''MovieInclude)

data MovieSortingKey = MovieName | MovieAddDate deriving stock (Eq, Show, Bounded, Enum)
instance StrEnum MovieSortingKey where
    toString = \case
        MovieName -> "name"
        MovieAddDate -> "add_date"
$(deriveEnumParser ''MovieSortingKey)

data MovieFilter = Filter {package :: Maybe UUID, artist :: Maybe UUID, movie_type :: Maybe MovieType}
    deriving stock (Eq, Show, Generic)
instance ToSchema MovieFilter

instance FromDbToModel (Db.Movie Db.Result, Includeable (Maybe Image), Includeable Package, Includeable Artist, Includeable File) Movie where
    toModel (movie, thumbnail, package, artist, file) = Movie{..}
      where
        Db.Movie{uuid, name, registeredAt} = movie
        Rel8.Enum movieType = movie.movieType

instance FromDbToModel (Db.Movie Db.Result) Movie where
    toModel movie = Movie{..}
      where
        Db.Movie{uuid, name, registeredAt} = movie
        Rel8.Enum movieType = Db.movieType movie
        thumbnail = NotIncluded
        package = NotIncluded
        artist = NotIncluded
        file = NotIncluded
