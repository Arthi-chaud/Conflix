{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Chapter (Chapter (..), ChapterInclude (..), ChapterSortingKey (..), ChapterFilter (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Artist (Artist)
import Conflix.Api.Models.Image
import Conflix.Api.Models.Includeable
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.Movie
import Data.Int
import Data.Swagger
import qualified Data.Text as T
import Data.UUID
import GHC.Generics

data Chapter = Chapter
    { chapterId :: UUID
    , chapterName :: T.Text
    , chapterStartTime :: Int64
    , chapterEndTime :: Int64
    , chapterMovie :: Includeable Movie
    , chapterThumbnail :: Includeable (Maybe Image)
    , chapterArtist :: Includeable Artist
    }
    deriving stock (Generic)

$(deriveToJSONAndSchemaForRecord ''Chapter "chapter")

data ChapterInclude = ChapterThumbnail | ChapterMovie | ChapterArtist deriving (Eq, Ord)
$(deriveFromHttpApiDataAndParamSchemaForEnum ''ChapterInclude ["thumbnail", "movie", "artist"])

data ChapterSortingKey = ChapterName | ChapterStartTime deriving (Eq, Show)
$(deriveFromHttpApiDataAndParamSchemaForEnum ''ChapterSortingKey ["name", "start_time"])

data ChapterFilter = Filter {movie :: Maybe UUID, artist :: Maybe UUID} deriving (Eq, Show, Generic, ToSchema)

instance FromDbToModel (Db.Chapter Db.Result, Includeable (Maybe Image), Includeable Movie, Includeable Artist) Chapter where
    toModel (Db.Chapter{..}, chapterThumbnail, chapterMovie, chapterArtist) = Chapter{..}
