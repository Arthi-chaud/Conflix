module Conflix.Api.Models.Artist (Artist (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Image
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
    , artistImage :: Maybe Image
    }
    deriving (Generic)

$(deriveToJSONAndSchemaForRecord ''Artist "artist")

instance FromDbToModel (Db.Artist Db.Result, Maybe Image) Artist where
    toModel (Db.Artist{..}, artistImage) = Artist{..}
