{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.Artist (Artist (..), artistSchema) where

import Data.Int
import Data.Text
import Data.Time.Clock
import Data.UUID
import GHC.Generics
import Rel8

data Artist f = Artist
    { pk :: Column f Int64
    , uuid :: Column f UUID
    , name :: Column f Text
    , registeredAt :: Column f UTCTime
    , imagePk :: Column f (Maybe Int64)
    }
    deriving stock (Generic)
    deriving anyclass (Rel8able)

artistSchema :: TableSchema (Artist Name)
artistSchema =
    TableSchema
        { name = QualifiedName "artists" Nothing
        , columns =
            Artist
                { pk = "pk"
                , uuid = "id"
                , name = "name"
                , registeredAt = "registered_at"
                , imagePk = "image_pk"
                }
        }
