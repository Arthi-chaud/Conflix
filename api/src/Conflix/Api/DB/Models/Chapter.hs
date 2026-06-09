{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.Chapter (Chapter (..), chapterSchema) where

import Data.Int
import Data.Text
import Data.UUID
import GHC.Generics
import Rel8

data Chapter f = Chapter
    { chapterPk :: Column f Int64
    , chapterId :: Column f UUID
    , chapterName :: Column f Text
    , chapterThumbnailPk :: Column f (Maybe Int64)
    , chapterStartTime :: Column f Int64
    , chapterEndTime :: Column f Int64
    , chapterMoviePk :: Column f Int64
    }
    deriving stock (Generic)
    deriving anyclass (Rel8able)
deriving stock instance (f ~ Result) => Show (Chapter f)

chapterSchema :: TableSchema (Chapter Name)
chapterSchema =
    TableSchema
        { name = QualifiedName "chapters" Nothing
        , columns =
            Chapter
                { chapterPk = "pk"
                , chapterId = "id"
                , chapterName = "name"
                , chapterThumbnailPk = "thumbnail_pk"
                , chapterStartTime = "start_time"
                , chapterEndTime = "end_time"
                , chapterMoviePk = "movie_pk"
                }
        }
