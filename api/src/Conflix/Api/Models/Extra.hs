module Conflix.Api.Models.Extra (Extra (..), ExtraType (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Db.Models.Extra (ExtraType (..))
import Conflix.Api.Models.Artist
import Conflix.Api.Models.File
import Conflix.Api.Models.Image (Image)
import Conflix.Api.Models.Includeable (Includeable, fromMaybe)
import Conflix.Api.Models.Internal.FromDbModel
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.Package (Package)
import Data.Aeson.TH
import Data.Swagger (ToSchema)
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics

data Extra = Extra
    { extraId :: UUID
    , extraName :: T.Text
    , extraType :: ExtraType
    , extraRegisteredAt :: UTCTime
    , extraThumbnail :: Maybe Image
    , extraPackage :: Includeable Package
    , extraArtist :: Includeable Artist
    , extraFile :: Includeable File
    }
    deriving (Generic)

$(deriveToJSON defaultOptions{constructorTagModifier = toSnakeCase} ''ExtraType)
$(deriveToJSON defaultOptions{fieldLabelModifier = toSnakeCase . dropPrefix "extra"} ''Extra)
instance ToSchema ExtraType
instance ToSchema Extra

instance FromDbToModel (Db.Extra Db.Result, Maybe Image, Maybe Package, Maybe Artist, Maybe File) Extra where
    toModel (Db.Extra{..}, extraThumbnail, package, artist, file) = Extra{..}
      where
        extraPackage = fromMaybe package
        extraArtist = fromMaybe artist
        extraFile = fromMaybe file
