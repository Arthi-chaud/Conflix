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
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.Package
import Data.Swagger (ToSchema)
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics
import qualified Rel8

data Movie = Movie
    { movieId :: UUID
    , movieName :: T.Text
    , movieType :: MovieType
    , movieRegisteredAt :: UTCTime
    , movieThumbnail :: Includeable (Maybe Image)
    , moviePackage :: Includeable Package
    , movieArtist :: Includeable Artist
    , movieFile :: Includeable File
    }
    deriving (Generic)

$(deriveToJSONAndSchemaForEnum ''MovieType)
$(deriveFromHttpApiDataAndParamSchemaForEnum ''MovieType ["concert", "documentary", "movie", "other"])
$(deriveToJSONAndSchemaForRecord ''Movie "movie")

data MovieInclude = MovieThumbnail | MoviePackage | MovieArtist | MovieFile deriving (Eq, Ord)
$(deriveFromHttpApiDataAndParamSchemaForEnum ''MovieInclude ["thumbnail", "package", "artist", "file"])

data MovieSortingKey = MovieName | MovieAddDate deriving (Eq, Show)
$(deriveFromHttpApiDataAndParamSchemaForEnum ''MovieSortingKey ["name", "add_date"])

data MovieFilter = Filter {package :: Maybe UUID, artist :: Maybe UUID, movie_type :: Maybe MovieType} deriving (Eq, Show, Generic, ToSchema)

instance FromDbToModel (Db.Movie Db.Result, Includeable (Maybe Image), Includeable Package, Includeable Artist, Includeable File) Movie where
    toModel (movie, movieThumbnail, moviePackage, movieArtist, movieFile) = Movie{..}
      where
        Db.Movie{movieId, movieName, movieRegisteredAt} = movie
        Rel8.Enum movieType = Db.movieType movie

instance FromDbToModel (Db.Movie Db.Result) Movie where
    toModel movie = Movie{..}
      where
        Db.Movie{movieId, movieName, movieRegisteredAt} = movie
        Rel8.Enum movieType = Db.movieType movie
        movieThumbnail = NotIncluded
        moviePackage = NotIncluded
        movieArtist = NotIncluded
        movieFile = NotIncluded
