{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Artist (Artist (..), ArtistSortingKey (..), ArtistInclude (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Image
import Conflix.Api.Models.Includeable (Includeable (NotIncluded))
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics

data Artist = Artist
    { artistId :: UUID
    , artistName :: T.Text
    , artistRegisteredAt :: UTCTime
    , artistImage :: Includeable (Maybe Image)
    }
    deriving (Show, Generic)
$(deriveToJSONAndSchemaForRecord ''Artist "artist")

data ArtistInclude = ArtistImage deriving (Eq, Ord)
$(deriveFromHttpApiDataAndParamSchemaForEnum ''ArtistInclude ["image"])

data ArtistSortingKey = ArtistName | ArtistAddDate deriving (Eq, Show)
$(deriveFromHttpApiDataAndParamSchemaForEnum ''ArtistSortingKey ["name", "add_date"])

instance FromDbToModel (Db.Artist Db.Result, Includeable (Maybe Image)) Artist where
    toModel (Db.Artist{..}, artistImage) = Artist{..}

instance FromDbToModel (Db.Artist Db.Result) Artist where
    toModel Db.Artist{..} = Artist{..}
      where
        artistImage = NotIncluded
