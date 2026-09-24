{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.Chapter (Chapter (..), chapterSchema) where

import Data.Int
import Data.Text
import Data.UUID
import Rel8
import Rel8.TH

data Chapter f = Chapter
    { pk :: Column f Int64
    , uuid :: Column f UUID
    , name :: Column f Text
    , thumbnailPk :: Column f (Maybe Int64)
    , startTime :: Column f Int64
    , endTime :: Column f Int64
    , moviePk :: Column f Int64
    }

deriveRel8able ''Chapter

chapterSchema :: TableSchema (Chapter Name)
chapterSchema =
    TableSchema
        { name = QualifiedName "chapters" Nothing
        , columns =
            Chapter
                { pk = "pk"
                , uuid = "id"
                , name = "name"
                , thumbnailPk = "thumbnail_pk"
                , startTime = "start_time"
                , endTime = "end_time"
                , moviePk = "movie_pk"
                }
        }
