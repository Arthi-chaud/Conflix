module Conflix.Api.Models.Image (Image (..), ImageType (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Db.Models.Image (ImageType (..))
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import qualified Data.Text as T
import Data.UUID
import GHC.Generics

data Image = Image
    { imageId :: UUID
    , imageType :: ImageType
    , imageBlurhash :: Maybe T.Text
    , imageAspectRatio :: Maybe Double
    , imageColors :: Maybe [String]
    }
    deriving (Generic)

$(deriveToJSONAndSchemaForEnum ''ImageType)
$(deriveToJSONAndSchemaForRecord ''Image "image")

instance FromDbToModel (Db.Image Db.Result) Image where
    toModel Db.Image{..} = Image{..}
