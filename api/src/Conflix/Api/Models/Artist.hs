{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE UndecidableInstances #-}

module Conflix.Api.Models.Artist (
    Artist (..),
    ArtistFilter (..),
    ArtistSortingKey (..),
    ArtistInclude (..),
    ArtistMetadata (..),
    ArtistMetadataDto (..),
) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Image
import Conflix.Api.Models.Includeable (Includeable (NotIncluded))
import Conflix.Api.Models.Internal.Enum
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Data.Int
import qualified Data.Maybe
import qualified Data.OpenApi as OpenApi
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics

data Artist = Artist
    { uuid :: UUID
    , name :: T.Text
    , registeredAt :: UTCTime
    , image :: Includeable (Maybe Image)
    , metadata :: Includeable ArtistMetadata
    }
    deriving stock (Show, Generic)

data ArtistMetadata = ArtistMetadata
    { description :: Maybe T.Text
    , discogsId :: Maybe Int64
    }
    deriving stock (Show, Generic)

$(deriveRecordSerialiser ''ArtistMetadata "")
$(deriveRecordSerialiser ''Artist "")

newtype ArtistFilter = Filter {name :: Maybe T.Text}
    deriving stock (Eq, Show, Generic)

instance OpenApi.ToSchema ArtistFilter

data ArtistInclude = ArtistImage | ArtistExternalMetadata deriving stock (Eq, Ord, Bounded, Enum)
instance StrEnum ArtistInclude where
    toString = \case
        ArtistImage -> "image"
        ArtistExternalMetadata -> "metadata"
$(deriveEnumParser ''ArtistInclude)

data ArtistSortingKey = ArtistName | ArtistAddDate deriving stock (Eq, Show, Bounded, Enum)
instance StrEnum ArtistSortingKey where
    toString = \case
        ArtistName -> "name"
        ArtistAddDate -> "add_date"
$(deriveEnumParser ''ArtistSortingKey)

instance FromDbToModel (Db.Artist Db.Result, Includeable (Maybe Image), Includeable (Maybe ArtistMetadata)) Artist where
    toModel (Db.Artist{name = n, ..}, image, mmetadata) = Artist{name = n, ..}
      where
        metadata = Data.Maybe.fromMaybe (ArtistMetadata Nothing Nothing) <$> mmetadata

instance FromDbToModel (Db.Artist Db.Result) Artist where
    toModel Db.Artist{name = n, ..} = Artist{name = n, ..}
      where
        image = NotIncluded
        metadata = NotIncluded

instance FromDbToModel (Db.ArtistMetadata Db.Result) ArtistMetadata where
    toModel Db.ArtistMetadata{..} = ArtistMetadata{..}

data ArtistMetadataDto = ArtistMetadataDto
    { description :: Maybe T.Text
    , discogsId :: Maybe Int64
    }
    deriving stock (Show, Generic)
$(deriveRecordParser ''ArtistMetadataDto "")
