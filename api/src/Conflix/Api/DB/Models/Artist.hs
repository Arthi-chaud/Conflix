{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.Artist (Artist (..), artistSchema) where

import Data.Int
import Data.Text
import Data.Time.Clock
import Data.UUID
import GHC.Generics
import Rel8

data Artist f = Artist
    { artistPk :: Column f Int64
    , artistId :: Column f UUID
    , artistName :: Column f Text
    , artistRegisteredAt :: Column f UTCTime
    , artistImagePk :: Column f (Maybe Int64)
    }
    deriving stock (Generic)
    deriving anyclass (Rel8able)
deriving stock instance (f ~ Result) => Show (Artist f)

artistSchema :: TableSchema (Artist Name)
artistSchema =
    TableSchema
        { name = QualifiedName "artists" Nothing
        , columns =
            Artist
                { artistPk = "pk"
                , artistId = "id"
                , artistName = "name"
                , artistRegisteredAt = "registered_at"
                , artistImagePk = "image_pk"
                }
        }
