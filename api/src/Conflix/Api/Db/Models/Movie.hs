{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.Movie (MovieType (..), Movie (..), movieSchema) where

import Conflix.Api.Db.Models.Internal.TH
import Data.Int
import Data.Text
import Data.Time.Clock
import Data.UUID
import GHC.Generics
import Rel8

data MovieType = Concert | Documentary | RealMovie | OtherMovieType
    deriving stock (Eq, Show, Bounded, Prelude.Enum, Generic)

makeDBEnum ''MovieType "movie_type" ["concert", "documentary", "movie", "other"]

data Movie f = Movie
    { pk :: Column f Int64
    , uuid :: Column f UUID
    , name :: Column f Text
    , movieType :: Column f (Rel8.Enum MovieType)
    , registeredAt :: Column f UTCTime
    , thumbnailPk :: Column f (Maybe Int64)
    , packagePk :: Column f Int64
    , artistPk :: Column f Int64
    , filePk :: Column f Int64
    }
    deriving stock (Generic)
    deriving anyclass (Rel8able)

movieSchema :: TableSchema (Movie Name)
movieSchema =
    TableSchema
        { name = QualifiedName "movies" Nothing
        , columns =
            Movie
                { pk = "pk"
                , uuid = "id"
                , name = "name"
                , movieType = "type"
                , registeredAt = "registered_at"
                , thumbnailPk = "thumbnail_pk"
                , artistPk = "artist_pk"
                , packagePk = "package_pk"
                , filePk = "file_pk"
                }
        }
