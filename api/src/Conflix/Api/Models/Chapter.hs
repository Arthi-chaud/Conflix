{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Chapter (
    Chapter (..),
    ChapterInclude (..),
    ChapterSortingKey (..),
    ChapterFilter (..),
    ChapterDTO (..),
) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Artist (Artist)
import Conflix.Api.Models.Image
import Conflix.Api.Models.Includeable
import Conflix.Api.Models.Internal.Enum
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.Movie
import Data.Int
import qualified Data.OpenApi as OpenApi
import qualified Data.Text as T
import Data.UUID
import GHC.Generics

data Chapter = Chapter
    { uuid :: UUID
    , name :: T.Text
    , startTime :: Int64
    , endTime :: Int64
    , movie :: Includeable Movie
    , thumbnail :: Includeable (Maybe Image)
    , artist :: Includeable Artist
    }
    deriving stock (Generic)

$(deriveRecordSerialiser ''Chapter "chapter")

data ChapterInclude = ChapterThumbnail | ChapterMovie | ChapterArtist deriving stock (Eq, Ord, Bounded, Enum)
instance StrEnum ChapterInclude where
    toString = \case
        ChapterThumbnail -> "thumbnail"
        ChapterMovie -> "movie"
        ChapterArtist -> "artist"
$(deriveEnumParser ''ChapterInclude)

data ChapterSortingKey = ChapterName | ChapterStartTime deriving stock (Eq, Show, Bounded, Enum)
instance StrEnum ChapterSortingKey where
    toString = \case
        ChapterName -> "name"
        ChapterStartTime -> "start_time"
$(deriveEnumParser ''ChapterSortingKey)

data ChapterFilter = Filter {movie :: Maybe UUID, artist :: Maybe UUID} deriving stock (Eq, Show, Generic)

instance OpenApi.ToSchema ChapterFilter

instance FromDbToModel (Db.Chapter Db.Result, Includeable (Maybe Image), Includeable Movie, Includeable Artist) Chapter where
    toModel (Db.Chapter{..}, thumbnail, movie, artist) = Chapter{..}

data ChapterDTO = ChapterDTO
    { name :: T.Text
    , startTime :: Int64
    , endTime :: Int64
    , movieId :: UUID
    }
    deriving stock (Generic)

$(deriveRecordParser ''ChapterDTO "")
