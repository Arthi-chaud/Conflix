{-# OPTIONS_GHC -Wno-orphans #-}

module Conflix.Api.Models.Image (Image (..), ImageType (..)) where

import Conflix.Api.Db.Models.Image (ImageType (..))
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
