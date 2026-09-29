{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.Artist (
    Artist (..),
    artistSchema,
    ArtistMetadata (..),
    artistMetadataSchema,
) where

import Data.Int
import Data.Text
import Data.Time.Clock
import Data.UUID
import Rel8
import Rel8.TH

data Artist f = Artist
    { pk :: Column f Int64
    , uuid :: Column f UUID
    , name :: Column f Text
    , registeredAt :: Column f UTCTime
    , imagePk :: Column f (Maybe Int64)
    }

deriveRel8able ''Artist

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

data ArtistMetadata f = ArtistMetadata
    { pk :: Column f Int64
    , artistPk :: Column f Int64
    , description :: Column f (Maybe Text)
    , discogsId :: Column f (Maybe Int64)
    }

deriveRel8able ''ArtistMetadata

artistMetadataSchema :: TableSchema (ArtistMetadata Name)
artistMetadataSchema =
    TableSchema
        { name = QualifiedName "artist_metadata" Nothing
        , columns =
            ArtistMetadata
                { pk = "pk"
                , description = "description"
                , discogsId = "discogs_id"
                , artistPk = "artist_pk"
                }
        }
