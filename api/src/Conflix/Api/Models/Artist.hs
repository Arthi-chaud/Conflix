module Conflix.Api.Models.Artist (Artist (..)) where

import Conflix.Api.Models.Image
import Conflix.Api.Models.Internal.Utils
import Data.Aeson.TH
import Data.Swagger (ToSchema)
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics

data Artist = Artist
    { artistId :: UUID
    , artistName :: T.Text
    , artistRegisteredAt :: UTCTime
    , artistImage :: Maybe Image
    }
    deriving (Generic)

$(deriveToJSON defaultOptions{fieldLabelModifier = toSnakeCase . dropPrefix "artist"} ''Artist)

instance ToSchema Artist
