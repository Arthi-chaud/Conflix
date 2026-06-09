module Conflix.Api.Models.Image (Image (..), ImageType (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Db.Models.Image (ImageType (..))
import Conflix.Api.Models.Internal.FromDbModel
import Conflix.Api.Models.Internal.Utils
import Data.Aeson
import Data.Aeson.TH
import Data.Swagger (ToSchema)
import qualified Data.Text as T
import Data.UUID
import GHC.Generics

data Image = Image
    { imageId :: UUID
    , imageType :: ImageType
    , imageBlurhash :: T.Text
    , imageAspectRatio :: Double
    , imageColors :: [String]
    }
    deriving (Generic)

$(deriveToJSON defaultOptions{constructorTagModifier = toSnakeCase} ''ImageType)
$(deriveToJSON defaultOptions{fieldLabelModifier = toSnakeCase . dropPrefix "image"} ''Image)

instance ToSchema ImageType
instance ToSchema Image

instance FromDbToModel (Db.Image Db.Result) Image where
    toModel Db.Image{..} = Image{..}
