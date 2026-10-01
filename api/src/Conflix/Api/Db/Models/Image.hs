{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.Image (
    Image (..),
    ImageType (..),
    imageSchema,
) where

import Conflix.Api.Db.Models.Internal.TH (makeDBEnum)
import Data.Int
import Data.Text
import Data.UUID
import GHC.Generics
import Rel8
import Rel8.TH

data ImageType = Poster | Banner | Avatar | Thumbnail | Logo | Backdrop
    deriving stock (Eq, Show, Bounded, Prelude.Enum, Generic)

makeDBEnum ''ImageType "image_type" ["poster", "banner", "avatar", "thumbnail", "logo", "backdrop"]

data Image f = Image
    { pk :: Column f Int64
    , uuid :: Column f UUID
    , imageType :: Column f (Rel8.Enum ImageType)
    , blurhash :: Column f (Maybe Text)
    , aspectRatio :: Column f (Maybe Double)
    , colors :: Column f (Maybe [Int64])
    , file_pk :: Column f (Maybe Int64)
    }

deriveRel8able ''Image

imageSchema :: TableSchema (Image Name)
imageSchema =
    TableSchema
        { name = QualifiedName "images" Nothing
        , columns =
            Image
                { pk = "pk"
                , uuid = "id"
                , imageType = "type"
                , blurhash = "blurhash"
                , aspectRatio = "aspect_ratio"
                , colors = "colors"
                , file_pk = "file_pk"
                }
        }
