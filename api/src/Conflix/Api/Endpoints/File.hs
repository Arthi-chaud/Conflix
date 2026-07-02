{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Endpoints.File (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Error
import Conflix.Api.Models.File (File, UpdateFile)
import qualified Conflix.Api.Repos.File as Repo
import Control.Monad
import Data.UUID
import Servant
import Servant.Swagger.Tag

type API =
    SwaggerTag "File"
        :> "files"
        :> ( ( Capture "id" UUID
                :> Summary "Get info about a file "
                :> Get '[JSON] File
             )
                :<|> ( Capture "id" UUID
                        :> ReqBody '[JSON] UpdateFile
                        :> Summary "Update info about a file "
                        :> Put '[JSON] File
                     )
           )

endpoints :: ServerT API AppM
endpoints = getFile :<|> updateFile

getFile :: UUID -> AppM File
getFile =
    Repo.getFileById >=> \case
        Just file -> pure file
        _ -> throwError $ mkError NotFound "File not found"

updateFile :: UUID -> UpdateFile -> AppM File
updateFile fuuid dto =
    Repo.updateFile fuuid dto >>= \case
        Just file -> pure file
        _ -> throwError $ mkError NotFound "File not found"
