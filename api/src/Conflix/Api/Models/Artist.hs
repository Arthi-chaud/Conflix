{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Artist (Artist (..), ArtistSortingKey (..), ArtistInclude (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Image
import Conflix.Api.Models.Includeable (Includeable)
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Data.Swagger
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics
import Lens.Micro

data Artist = Artist
    { artistId :: UUID
    , artistName :: T.Text
    , artistRegisteredAt :: UTCTime
    , artistImage :: Includeable (Maybe Image)
    }
    deriving (Show, Generic)

data ArtistInclude = ArtistImage deriving (Eq, Ord)
$(deriveFromHttpApiDataAndParamSchemaForEnum ''ArtistInclude ["image"])

$(deriveToJSONAndSchemaForRecord ''Artist "artist")

data ArtistSortingKey = ArtistName | AddDate deriving (Eq, Show)

$(deriveFromHttpApiDataAndParamSchemaForEnum ''ArtistSortingKey ["name", "add_date"])

instance FromDbToModel (Db.Artist Db.Result, Includeable (Maybe Image)) Artist where
    toModel (Db.Artist{..}, artistImage) = Artist{..}
