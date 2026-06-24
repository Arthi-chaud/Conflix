{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Endpoints.Image (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Error
import Conflix.Api.ImageProcessor (ImageProcessor (outputChan, processChan), ImageProcessorError (..))
import Conflix.Api.Models.Image (Image)
import Conflix.Api.Models.ImageUpload (ImageUpload)
import qualified Conflix.Api.Repos.Image as Repo
import Conflix.Common.Logger (logAttention_, logTrace_)
import Control.Concurrent (readChan, writeChan)
import Control.Monad
import Control.Monad.Reader (asks, liftIO)
import qualified Data.Text as T
import Data.UUID
import Servant
import Servant.Multipart
import Servant.Swagger.Tag
import Text.Printf

type API =
    SwaggerTag "Image"
        :> "images"
        :> ( ( Capture "id" UUID
                :> Summary "Get info about an image"
                :> Get '[JSON] Image
             )
                :<|> ( MultipartForm Mem ImageUpload -- NOTE: Summary does not work
                        :> Post '[JSON] Image
                     )
           )

endpoints :: ServerT API AppM
endpoints = getImage :<|> saveImage

getImage :: UUID -> AppM Image
getImage =
    Repo.getImageById >=> \case
        Just image -> pure image
        _ -> throwError $ mkError NotFound "Image not found"

saveImage :: ImageUpload -> AppM Image
saveImage imgUpload = do
    proc <- asks imageProcessor
    liftIO $ writeChan (processChan proc) imgUpload
    res <- liftIO $ readChan (outputChan proc)
    case res of
        Right img -> return img
        Left (ResourceNotFound rType) -> throwError $ mkError NotFound $ printf "%s not found" $ show rType
        Left (ImageDecodingError err) -> do
            logAttention_ "Failed to process image"
            logTrace_ (T.pack err)
            throwError $ mkError BadRequest err
        Left (OtherError err) -> do
            logAttention_ "An error occured when processing image"
            logTrace_ (T.pack err)
            throwError $ mkError InternalError err
