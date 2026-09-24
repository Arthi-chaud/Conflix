{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.File (File (..), fileSchema) where

import Conflix.Api.Db.Models.VideoQuality
import Data.Int
import Data.Text
import Data.Time.Clock
import Data.UUID
import Rel8
import Rel8.TH

data File f = File
    { pk :: Column f Int64
    , uuid :: Column f UUID
    , path :: Column f Text
    , quality :: Column f (Maybe (Rel8.Enum VideoQuality))
    , duration :: Column f (Maybe Int64)
    , registeredAt :: Column f UTCTime
    }

deriveRel8able ''File

fileSchema :: TableSchema (File Name)
fileSchema =
    TableSchema
        { name = QualifiedName "files" Nothing
        , columns =
            File
                { pk = "pk"
                , uuid = "id"
                , path = "path"
                , quality = "quality"
                , duration = "duration"
                , registeredAt = "registered_at"
                }
        }
