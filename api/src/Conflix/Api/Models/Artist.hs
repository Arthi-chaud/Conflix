{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Artist (Artist (..), ArtistFilter (..), ArtistSortingKey (..), ArtistInclude (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Image
import Conflix.Api.Models.Includeable (Includeable (NotIncluded))
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Data.Aeson
import Data.Swagger
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics

data Artist = Artist
    { uuid :: UUID
    , name :: T.Text
    , registeredAt :: UTCTime
    , image :: Includeable (Maybe Image)
    }
    deriving (Show, Generic)
$(deriveRecordSerialiser ''Artist "artist")

newtype ArtistFilter = Filter {name :: Maybe T.Text} deriving (Eq, Show, Generic, ToSchema)

data ArtistInclude = ArtistImage deriving (Eq, Ord, Bounded, Enum)
instance ToJSON ArtistInclude where
    toJSON = \case
        ArtistImage -> "image"
$(deriveEnumParser ''ArtistInclude)

data ArtistSortingKey = ArtistName | ArtistAddDate deriving (Eq, Show, Bounded, Enum)
instance ToJSON ArtistSortingKey where
    toJSON = \case
        ArtistName -> "name"
        ArtistAddDate -> "add_date"
$(deriveEnumParser ''ArtistSortingKey)

instance FromDbToModel (Db.Artist Db.Result, Includeable (Maybe Image)) Artist where
    toModel (Db.Artist{name = n, ..}, image) = Artist{name = n, ..}

instance FromDbToModel (Db.Artist Db.Result) Artist where
    toModel Db.Artist{name = n, ..} = Artist{name = n, ..}
      where
        image = NotIncluded
