{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Image (
    Image (..),
    ImageType (..),
    Blurhash,
    toText,
    unsafeToBlurhash,
) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Db.Models.Image (ImageType (..))
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Data.Aeson (ToJSON (toJSON))
import Data.Swagger
import qualified Data.Text as T
import Data.UUID (UUID)
import GHC.Generics
import Lens.Micro

newtype Blurhash = Blurhash {toText :: T.Text}

unsafeToBlurhash :: T.Text -> Blurhash
unsafeToBlurhash = Blurhash

instance ToJSON Blurhash where
    toJSON (Blurhash t) = toJSON t
instance ToSchema Blurhash where
    declareNamedSchema _ =
        pure $
            NamedSchema (Just "Blurhash") $
                mempty
                    & type_ ?~ SwaggerString
                    & example ?~ "LGF5]+Yk^6#M@-5c,1J5@[or[Q6."
                    & description ?~ "Blurhash of an image"
                    & externalDocs ?~ ExternalDocs Nothing (URL "https://blurha.sh")

data Image = Image
    { imageId :: UUID
    , imageType :: ImageType
    , imageBlurhash :: Maybe Blurhash
    , imageAspectRatio :: Maybe Double
    , imageColors :: Maybe [String]
    }
    deriving (Generic)

$(deriveToJSONAndSchemaForEnum ''ImageType)
$(deriveToJSONAndSchemaForRecord ''Image "image")

instance FromDbToModel (Db.Image Db.Result) Image where
    toModel image@Db.Image{imageId, imageType, imageAspectRatio, imageColors} = Image{..}
      where
        imageBlurhash = unsafeToBlurhash <$> Db.imageBlurhash image
