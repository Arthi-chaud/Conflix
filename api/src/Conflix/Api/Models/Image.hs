{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Image (
    Image (..),
    ImageType (..),

    -- * Blurhash
    Blurhash,
    toText,
    unsafeToBlurhash,

    -- * Image Color
    ImageColor,
    toWord32,
    toImageColor,
) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Db.Models.Image (ImageType (..))
import Conflix.Api.Models.Internal.Enum
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Data.Aeson (ToJSON (toJSON))
import Data.Bits
import Data.Maybe (isJust)
import Data.OpenApi
import qualified Data.OpenApi as OpenApi
import qualified Data.Text as T
import Data.UUID (UUID)
import Data.Word
import GHC.Generics
import Lens.Micro
import qualified Rel8
import Text.Printf (printf)

type ImageColors = [ImageColor]
newtype ImageColor = ImageColor {toWord32 :: Word32}

instance Show ImageColor where
    show (ImageColor w) = printf "#%x" (w .&. 0xffffff)

toImageColor :: (Integral a) => a -> ImageColor
toImageColor w = ImageColor (fromIntegral w .&. 0xffffff)

instance ToJSON ImageColor where
    toJSON = toJSON . show

instance OpenApi.ToSchema ImageColor where
    declareNamedSchema _ =
        pure $
            NamedSchema (Just "ImageColor") $
                mempty
                    & type_ ?~ OpenApiString
                    & example ?~ "0xffffff"
                    & description ?~ "One prominent color from an image"

newtype Blurhash = Blurhash {toText :: T.Text} deriving stock (Show)

unsafeToBlurhash :: T.Text -> Blurhash
unsafeToBlurhash = Blurhash

instance ToJSON Blurhash where
    toJSON (Blurhash t) = toJSON t
instance OpenApi.ToSchema Blurhash where
    declareNamedSchema _ =
        pure $
            NamedSchema (Just "Blurhash") $
                mempty
                    & type_ ?~ OpenApiString
                    & example ?~ "LGF5]+Yk^6#M@-5c,1J5@[or[Q6."
                    & description ?~ "Blurhash of an image"
                    & externalDocs ?~ ExternalDocs Nothing (URL "https://blurha.sh")

data Image = Image
    { uuid :: UUID
    , imageType :: ImageType
    , blurhash :: Maybe Blurhash
    , aspectRatio :: Maybe Double
    , colors :: Maybe ImageColors
    , hasFile :: Bool
    }
    deriving stock (Show, Generic)

instance StrEnum ImageType where
    toString = \case
        Poster -> "poster"
        Banner -> "banner"
        Thumbnail -> "thumbnail"
        Avatar -> "avatar"
        Logo -> "logo"
        Backdrop -> "backdrop"
$(deriveEnumSerialiser ''ImageType)
$(deriveEnumParser ''ImageType)
$(deriveRecordSerialiser ''Image "image")

instance FromDbToModel (Db.Image Db.Result) Image where
    toModel image@Db.Image{uuid = uuid, aspectRatio = aspectRatio} = Image{..}
      where
        Rel8.Enum imageType = Db.imageType image
        colors = fmap toImageColor <$> image.colors
        blurhash = unsafeToBlurhash <$> image.blurhash
        hasFile = isJust image.file_pk
