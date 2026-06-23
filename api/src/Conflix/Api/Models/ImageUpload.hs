{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Api.Models.ImageUpload (ImageUpload (..), ImageUploadTarget (..)) where

import Conflix.Api.Models.Image (ImageType)
import Conflix.Api.Models.Internal.Utils (deriveFromHttpApiDataAndParamSchemaForEnum)
import Data.Bifunctor
import Data.ByteString.Lazy (ByteString)
import Data.Swagger
import qualified Data.Text as T
import Data.UUID
import Servant
import Servant.Multipart
import Servant.Swagger
import Servant.Swagger.Internal (addParam)

data ImageUpload = ImageUpload
    { resourceType :: ImageUploadTarget
    , resourceId :: UUID
    , imageType :: ImageType
    , image :: ByteString
    }
    deriving (Eq, Show)

data ImageUploadTarget = Artist | Extra | Package | Movie deriving (Eq, Show)

deriveFromHttpApiDataAndParamSchemaForEnum ''ImageUploadTarget ["artist", "extra", "package", "movie"]

instance FromMultipart Mem ImageUpload where
    fromMultipart form =
        ImageUpload
            <$> (lookupInput "resource_type" form >>= targetFromText)
            <*> (lookupInput "resource_id" form >>= uuidFromText)
            <*> (lookupInput "image_type" form >>= imageTypeFromText)
            <*> (lookupFile "image" form >>= imageFromFd)
      where
        imageFromFd FileData{..} = if "image/jpeg" == fdFileCType then Right fdPayload else Left "Expected a JPEG image"
        targetFromText = first T.unpack . parseQueryParam
        imageTypeFromText = first T.unpack . parseQueryParam
        uuidFromText t = case fromText t of
            Nothing -> Left ""
            Just u -> Right u

-- Copied from https://github.com/ds-wizard/engine-backend/blob/c34df0cfc269cddc5894bf3c807179d0453df8f9/wizard-server/src/Wizard/Api/Resource/File/FileCreateSM.hs
instance
    (HasSwagger api) =>
    HasSwagger (MultipartForm backend ImageUpload :> api)
    where
    toSwagger _ = foldr addParam (toSwagger (Proxy :: Proxy api)) [resourceTargetField, resourceIdField, imageTypeField, image]
      where
        resourceTargetField =
            mkParam
                "resource_type"
                "Type of the resource to link the image to"
                (toParamSchema (Proxy :: Proxy ImageUploadTarget))
        resourceIdField =
            mkParam
                "resource_id"
                "UUID of the resource to link the image to"
                (toParamSchema (Proxy :: Proxy UUID))

        imageTypeField =
            mkParam
                "image_type"
                "Type of the image"
                (toParamSchema (Proxy :: Proxy ImageType))
        image =
            mkParam
                "image"
                "Image to upload"
                (mempty{_paramSchemaType = Just SwaggerFile})

        mkParam paramname desc paramschema =
            Param
                { _paramName = paramname
                , _paramDescription = Just desc
                , _paramRequired = Just True
                , _paramSchema =
                    ParamOther
                        ( mempty
                            { _paramOtherSchemaIn = ParamFormData
                            , _paramOtherSchemaParamSchema = paramschema
                            }
                        )
                }
