{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.Movie (MovieType (..), Movie (..), movieSchema) where

import Conflix.Api.Db.Models.Internal.TH
import Data.Int
import Data.Text
import Data.Time.Clock
import Data.UUID
import GHC.Generics
import Rel8

data MovieType = Concert | Documentary | RealMovie | OtherMovieType deriving (Eq, Show, Generic)

makeDBEnum ''MovieType "movie_type" ["concert", "documentary", "movie", "other"]

data Movie f = Movie
    { moviePk :: Column f Int64
    , movieId :: Column f UUID
    , movieName :: Column f Text
    , movieType :: Column f MovieType
    , movieRegisteredAt :: Column f UTCTime
    , movieThumbnailPk :: Column f (Maybe Int64)
    , moviePackagePk :: Column f Int64
    , movieArtistPk :: Column f Int64
    , movieFilePk :: Column f Int64
    }
    deriving stock (Generic)
    deriving anyclass (Rel8able)
deriving stock instance (f ~ Result) => Show (Movie f)

movieSchema :: TableSchema (Movie Name)
movieSchema =
    TableSchema
        { name = QualifiedName "movies" Nothing
        , columns =
            Movie
                { moviePk = "pk"
                , movieId = "id"
                , movieName = "name"
                , movieType = "type"
                , movieRegisteredAt = "registered_at"
                , movieThumbnailPk = "thumbnail_pk"
                , movieArtistPk = "artist_pk"
                , moviePackagePk = "package_pk"
                , movieFilePk = "file_pk"
                }
        }
