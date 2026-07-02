{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Endpoints.File (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Error
import Conflix.Api.Models.File (File, UpdateFile)
import qualified Conflix.Api.Repos.File as Repo
import Control.Monad
import Data.Text (Text)
import Data.UUID
import Servant
import Servant.Swagger.Tag

type API =
    SwaggerTag "File"
        :> "files"
        :> ( ( "filter-known"
                :> Summary "Filter a list of filepath. Returns the ones that are not known"
                :> ReqBody '[JSON] [Text]
                :> Get '[JSON] [Text]
             )
                :<|> ( Capture "id" UUID
                        :> Summary "Get info about a file"
                        :> Get '[JSON] File
                     )
                :<|> ( Capture "id" UUID
                        :> ReqBody '[JSON] UpdateFile
                        :> Summary "Update info about a file"
                        :> Put '[JSON] File
                     )
           )

endpoints :: ServerT API AppM
endpoints = filterPaths :<|> getFile :<|> updateFile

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

filterPaths :: [Text] -> AppM [Text]
filterPaths filePaths
    | length filePaths > 50 = throwError $ mkError BadRequest "The list should not have more than 50 items"
    | otherwise = Repo.filterUnknownPaths filePaths
