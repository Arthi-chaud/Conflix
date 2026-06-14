{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.File (File (..), fileSchema) where

import Conflix.Api.Db.Models.VideoQuality
import Data.Int
import Data.Text
import Data.Time.Clock
import Data.UUID
import GHC.Generics
import Rel8

data File f = File
    { filePk :: Column f Int64
    , fileId :: Column f UUID
    , filePath :: Column f Text
    , fileQuality :: Column f (Rel8.Enum VideoQuality)
    , fileDuration :: Column f Int64
    , fileRegisteredAt :: Column f UTCTime
    }
    deriving stock (Generic)
    deriving anyclass (Rel8able)

fileSchema :: TableSchema (File Name)
fileSchema =
    TableSchema
        { name = QualifiedName "files" Nothing
        , columns =
            File
                { filePk = "pk"
                , fileId = "id"
                , filePath = "path"
                , fileQuality = "quality"
                , fileDuration = "duration"
                , fileRegisteredAt = "registered_at"
                }
        }
