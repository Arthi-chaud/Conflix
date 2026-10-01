{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Api.Models.ImageUpload (ImageUpload (..), ImageUploadTarget (..)) where

import Conflix.Api.Db.Models (ImageType (..))
import Conflix.Api.Models.Image ()
import Conflix.Api.Models.Internal.Enum (StrEnum (toString))
import Conflix.Api.Models.Internal.Utils
import Data.Bifunctor
import Data.ByteString.Lazy (ByteString)
import qualified Data.ByteString.Lazy as BS
import qualified Data.HashMap.Strict.InsOrd as InsOrd
import Data.Int (Int64)
import Data.OpenApi
import qualified Data.Text as T
import Data.UUID
import Lens.Micro
import Servant
import Servant.Multipart
import Servant.OpenApi
import Servant.OpenApi.Internal
import Text.Printf

data ImageUpload = ImageUpload
    { resourceType :: ImageUploadTarget
    , resourceId :: UUID
    , imageType :: ImageType
    , image :: ByteString
    , filePath :: Maybe T.Text
    }
    deriving stock (Eq, Show)

data ImageUploadTarget = Artist | Extra | Package | Movie | Chapter deriving stock (Eq, Show, Bounded, Enum)

instance StrEnum ImageUploadTarget where
    toString = \case
        Artist -> "artist"
        Extra -> "extra"
        Package -> "package"
        Movie -> "movie"
        Chapter -> "chapter"
deriveEnumParser ''ImageUploadTarget

maxImageSize :: Int64
maxImageSize = 10 * 1000000

showMaxImageSize :: String
showMaxImageSize = printf "%dMb" (maxImageSize `div` 1000000)

instance FromMultipart Mem ImageUpload where
    fromMultipart form = do
        img <-
            ImageUpload
                <$> (lookupInput "resource_type" form >>= targetFromText)
                <*> (lookupInput "resource_id" form >>= uuidFromText)
                <*> (lookupInput "image_type" form >>= imageTypeFromText)
                <*> (lookupFile "image" form >>= imageFromFd)
                <*> pure (either (const Nothing) Just (lookupInput "image_path" form >>= imagePathFromText))
        maybe (pure img) Left $ curry validateImageType (imageType img) (resourceType img)
      where
        imageFromFd FileData{..}
            | not ("image/" `T.isPrefixOf` fdFileCType) = Left "Expected an image"
            | BS.length fdPayload > maxImageSize = Left $ printf "Image size is over the limit (%s)" showMaxImageSize
            | otherwise = Right fdPayload
        targetFromText = first T.unpack . parseQueryParam
        imageTypeFromText = first T.unpack . parseQueryParam
        imagePathFromText = first T.unpack . parseQueryParam
        uuidFromText t = case fromText t of
            Nothing -> Left ""
            Just u -> Right u
        validateImageType = \case
            (Banner, Package) -> Nothing
            (Poster, Package) -> Nothing
            (Logo, Package) -> Nothing
            (Backdrop, Package) -> Nothing
            (Avatar, Artist) -> Nothing
            (Thumbnail, Movie) -> Nothing
            (Thumbnail, Extra) -> Nothing
            (Thumbnail, Chapter) -> Nothing
            (Banner, _) -> Just "Banner images can only be linked to packages"
            (Backdrop, _) -> Just "Backdrops can only be linked to packages"
            (Logo, _) -> Just "Logos can only be linked to packages"
            (Poster, _) -> Just "Poster images can only be linked to packages"
            (Avatar, _) -> Just "Avatar images can only be linked to artists"
            (Thumbnail, _) -> Just "Thumbnail images can only be linked to movies,extras, or chapters"

-- Originally from from https://github.com/ds-wizard/engine-backend/blob/c34df0cfc269cddc5894bf3c807179d0453df8f9/wizard-server/src/Wizard/Api/Resource/File/FileCreateSM.hs
-- Used AI to adapt it for openapi3
instance
    (HasOpenApi api) =>
    HasOpenApi (MultipartForm backend ImageUpload :> api)
    where
    toOpenApi _ =
        toOpenApi (Proxy :: Proxy api)
            & addRequestBody
                ( mempty
                    & description ?~ "Image upload"
                    & required ?~ True
                    & content
                        .~ InsOrd.fromList
                            [ ("multipart/form-data", mediaType)
                            ]
                )
      where
        mediaType =
            mempty
                & schema ?~ Inline uploadSchema
                & encoding
                    .~ InsOrd.fromList
                        [ ("image", imageEncoding)
                        ]

        uploadSchema =
            mempty
                & type_ ?~ OpenApiObject
                & properties
                    .~ InsOrd.fromList
                        [ ("resource_type", Inline resourceTargetSchema)
                        , ("resource_id", Inline resourceIdSchema)
                        , ("image_type", Inline imageTypeSchema)
                        , ("image_path", Inline imagePathSchema)
                        , ("image", Inline imageSchema)
                        ]
                & required
                    .~ [ "resource_type"
                       , "resource_id"
                       , "image_type"
                       , "image"
                       ]

        resourceTargetSchema =
            toParamSchema (Proxy :: Proxy ImageUploadTarget)
        resourceIdSchema =
            toParamSchema (Proxy :: Proxy UUID)
        imageTypeSchema =
            toParamSchema (Proxy :: Proxy ImageType)
        imagePathSchema =
            toParamSchema (Proxy :: Proxy ImageType)
        imageSchema =
            mempty
                & type_ ?~ OpenApiString
                & format ?~ "binary"
                & description
                    ?~ T.pack
                        ( printf
                            "Image to upload (Max size: %s)"
                            showMaxImageSize
                        )

        imageEncoding =
            mempty
                & Data.OpenApi.contentType ?~ "image/*"
