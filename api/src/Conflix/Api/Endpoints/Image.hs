module Conflix.Api.Endpoints.Image (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Error
import Conflix.Api.Models.Image (Image)
import qualified Conflix.Api.Repos.Image as Repo
import Control.Monad
import Data.UUID
import Servant
import Servant.Swagger.Tag

type API =
    SwaggerTag "Image"
        :> "images"
        :> (Capture "id" UUID :> Summary "Get info about an image " :> Get '[JSON] Image)

endpoints :: ServerT API AppM
endpoints = getImage

getImage :: UUID -> AppM Image
getImage =
    Repo.getImageById >=> \case
        Just image -> pure image
        _ -> throwError $ mkError NotFound "Image not found"
