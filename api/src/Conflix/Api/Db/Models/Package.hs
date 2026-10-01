{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.Package (Package (..), packageSchema) where

import Data.Int
import Data.Text
import Data.Time.Clock
import Data.UUID
import Rel8
import Rel8.TH

data Package f = Package
    { pk :: Column f Int64
    , uuid :: Column f UUID
    , name :: Column f Text
    , registeredAt :: Column f UTCTime
    , releaseDate :: Column f (Maybe UTCTime)
    , artistPk :: Column f Int64
    , posterPk :: Column f (Maybe Int64)
    , bannerPk :: Column f (Maybe Int64)
    , logoPk :: Column f (Maybe Int64)
    , backdropPk :: Column f (Maybe Int64)
    }

deriveRel8able ''Package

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
                , logoPk = "logo_pk"
                , backdropPk = "backdrop_pk"
                }
        }
