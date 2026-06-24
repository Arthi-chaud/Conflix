module Conflix.Api.Endpoints.Image (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Error
import Conflix.Api.Models.Image (Image)
import Conflix.Api.Models.ImageUpload (ImageUpload)
import qualified Conflix.Api.Repos.Image as Repo
import Control.Monad
import Data.UUID
import Servant
import Servant.Multipart
import Servant.Swagger.Tag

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
saveImage = undefined
