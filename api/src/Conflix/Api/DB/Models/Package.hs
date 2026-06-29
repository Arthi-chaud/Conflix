{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.Package (Package (..), packageSchema) where

import Data.Int
import Data.Text
import Data.Time.Clock
import Data.UUID
import GHC.Generics
import Rel8

data Package f = Package
    { pk :: Column f Int64
    , uuid :: Column f UUID
    , name :: Column f Text
    , registeredAt :: Column f UTCTime
    , releaseDate :: Column f (Maybe UTCTime)
    , artistPk :: Column f Int64
    , posterPk :: Column f (Maybe Int64)
    , bannerPk :: Column f (Maybe Int64)
    }
    deriving stock (Generic)
    deriving anyclass (Rel8able)

packageSchema :: TableSchema (Package Name)
packageSchema =
    TableSchema
        { name = QualifiedName "packages" Nothing
        , columns =
            Package
                { pk = "pk"
                , uuid = "id"
                , name = "name"
                , registeredAt = "registered_at"
                , releaseDate = "release_date"
                , artistPk = "artist_pk"
                , posterPk = "poster_pk"
                , bannerPk = "banner_pk"
                }
        }
