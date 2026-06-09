{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.Package (Package (..), packageSchema) where

import Data.Int
import Data.Text
import Data.Time.Clock
import Data.UUID
import GHC.Generics
import Rel8

data Package f = Package
    { packagePk :: Column f Int64
    , packageId :: Column f UUID
    , packageName :: Column f Text
    , packageRegisteredAt :: Column f UTCTime
    , packageReleaseDate :: Column f (Maybe UTCTime)
    , packageArtistPk :: Column f Int64
    , packagePosterPk :: Column f (Maybe Int64)
    , packageBannerPk :: Column f (Maybe Int64)
    }
    deriving stock (Generic)
    deriving anyclass (Rel8able)
deriving stock instance (f ~ Result) => Show (Package f)

packageSchema :: TableSchema (Package Name)
packageSchema =
    TableSchema
        { name = QualifiedName "packages" Nothing
        , columns =
            Package
                { packagePk = "pk"
                , packageId = "id"
                , packageName = "name"
                , packageRegisteredAt = "registered_at"
                , packageReleaseDate = "release_date"
                , packageArtistPk = "artist_pk"
                , packagePosterPk = "poster_pk"
                , packageBannerPk = "banner_pk"
                }
        }
