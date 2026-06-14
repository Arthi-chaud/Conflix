{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.Image (
    Image (..),
    ImageType (..),
    imageSchema,
) where

import Conflix.Api.Db.Models.Internal.TH (makeDBEnum)
import Data.Int
import qualified Data.Text as T
import Data.UUID
import GHC.Generics
import Rel8

data ImageType = Poster | Banner | Avatar | Thumbnail
    deriving (Eq, Show, Generic)

makeDBEnum ''ImageType "image_type" ["poster", "banner", "avatar", "thumbnail"]

data Image f = Image
    { imagePk :: Column f Int64
    , imageId :: Column f UUID
    , imageType :: Column f (Rel8.Enum ImageType)
    , imageBlurhash :: Column f (Maybe T.Text)
    , imageAspectRatio :: Column f (Maybe Double)
    , imageColors :: Column f (Maybe [Int64])
    }
    deriving stock (Generic)
    deriving anyclass (Rel8able)

imageSchema :: TableSchema (Image Name)
imageSchema =
    TableSchema
        { name = QualifiedName "images" Nothing
        , columns =
            Image
                { imagePk = "pk"
                , imageId = "id"
                , imageType = "type"
                , imageBlurhash = "blurhash"
                , imageAspectRatio = "aspect_ratio"
                , imageColors = "colors"
                }
        }
