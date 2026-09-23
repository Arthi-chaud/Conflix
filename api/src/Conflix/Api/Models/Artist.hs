{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE UndecidableInstances #-}

module Conflix.Api.Models.Artist (Artist (..), ArtistFilter (..), ArtistSortingKey (..), ArtistInclude (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Image
import Conflix.Api.Models.Includeable (Includeable (NotIncluded))
import Conflix.Api.Models.Internal.Enum
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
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
    }
    deriving stock (Show, Generic)
$(deriveRecordSerialiser ''Artist "artist")

newtype ArtistFilter = Filter {name :: Maybe T.Text}
    deriving stock (Eq, Show, Generic)

instance OpenApi.ToSchema ArtistFilter

data ArtistInclude = ArtistImage deriving stock (Eq, Ord, Bounded, Enum)
instance StrEnum ArtistInclude where
    toString = \case
        ArtistImage -> "image"
$(deriveEnumParser ''ArtistInclude)

data ArtistSortingKey = ArtistName | ArtistAddDate deriving stock (Eq, Show, Bounded, Enum)
instance StrEnum ArtistSortingKey where
    toString = \case
        ArtistName -> "name"
        ArtistAddDate -> "add_date"
$(deriveEnumParser ''ArtistSortingKey)

instance FromDbToModel (Db.Artist Db.Result, Includeable (Maybe Image)) Artist where
    toModel (Db.Artist{name = n, ..}, image) = Artist{name = n, ..}

instance FromDbToModel (Db.Artist Db.Result) Artist where
    toModel Db.Artist{name = n, ..} = Artist{name = n, ..}
      where
        image = NotIncluded
