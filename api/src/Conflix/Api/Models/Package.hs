module Conflix.Api.Models.Package (Package (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Artist
import Conflix.Api.Models.Image
import Conflix.Api.Models.Includeable
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Data.Int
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

$(deriveToJSONAndSchemaForRecord ''Package "package")

instance FromDbToModel (Db.Package Db.Result, Maybe Image, Maybe Image, Maybe Artist) Package where
    toModel (Db.Package{..}, packagePoster, packageBanner, artist) = Package{..}
      where
        packageArtist = fromMaybe artist
