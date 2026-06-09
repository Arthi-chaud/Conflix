module Conflix.Api.Models.Package (Package (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Artist
import Conflix.Api.Models.Image
import Conflix.Api.Models.Includeable
import Conflix.Api.Models.Internal.FromDbModel
import Conflix.Api.Models.Internal.Utils
import Data.Aeson.TH
import Data.Int
import Data.Swagger (ToSchema)
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics (Generic)

data Package = Package
    { packagePk :: Int64
    , packageId :: UUID
    , packageName :: T.Text
    , packageRegisteredAt :: UTCTime
    , packageReleaseDate :: Maybe UTCTime
    , packageArtist :: Includeable Artist
    , packagePoster :: Maybe Image
    , packageBanner :: Maybe Image
    }
    deriving stock (Generic)

$(deriveToJSON defaultOptions{fieldLabelModifier = toSnakeCase . dropPrefix "package"} ''Package)

instance ToSchema Package

instance FromDbToModel (Db.Package Db.Result, Maybe Image, Maybe Image, Maybe Artist) Package where
    toModel (Db.Package{..}, packagePoster, packageBanner, artist) = Package{..}
      where
        packageArtist = fromMaybe artist
