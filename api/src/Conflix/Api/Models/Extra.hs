module Conflix.Api.Models.Extra (Extra (..), ExtraType (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Db.Models.Extra (ExtraType (..))
import Conflix.Api.Models.Artist
import Conflix.Api.Models.File
import Conflix.Api.Models.Image (Image)
import Conflix.Api.Models.Includeable (Includeable, fromMaybe)
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.Package (Package)
import Data.Aeson.TH
import Data.Swagger (ToSchema)
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics
import qualified Rel8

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
instance ToSchema ExtraType
$(deriveToJSONAndSchemaForRecord ''Extra "extra")

instance FromDbToModel (Db.Extra Db.Result, Maybe Image, Maybe Package, Maybe Artist, Maybe File) Extra where
    toModel (extra, extraThumbnail, package, artist, file) = Extra{..}
      where
        Db.Extra{extraId, extraName, extraRegisteredAt} = extra
        Rel8.Enum extraType = Db.extraType extra
        extraPackage = fromMaybe package
        extraArtist = fromMaybe artist
        extraFile = fromMaybe file
