{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Endpoints.File (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Endpoints.Internal.Utils
import Conflix.Api.Models.File (File, FileFilter (..), UpdateFile)
import Conflix.Api.Models.Image (Image (..))
import qualified Conflix.Api.Repos.File as Repo
import qualified Conflix.Api.Repos.Image as Repo
import Conflix.Common.Image (deleteImageDir)
import Conflix.Common.Server
import Conflix.Common.Swagger
import Control.Monad
import Control.Monad.IO.Class
import Control.Monad.Reader
import Data.Aeson (ToJSON)
import Data.Swagger (ToSchema)
import Data.Text (Text)
import qualified Data.Text as T
import Data.Text.Encoding.Base64.URL (decodeBase64Untyped)
import Data.UUID
import GHC.Generics
import Servant

newtype FileDeletionResponse = FileDeletionResponse {message :: T.Text} deriving stock (Generic)

instance ToJSON FileDeletionResponse
instance ToSchema FileDeletionResponse

type API =
    SwaggerTag "File"
        :> "files"
        :> ( ( "filter-unknown"
                :> Summary "Filter a list of filepath. Returns the ones that are not known"
                :> ReqBody '[JSON] [Text]
                :> Get '[JSON] [Text]
             )
                :<|> ( Capture "id" UUID
                        :> Summary "Get info about a file"
                        :> Get '[JSON] File
                     )
                :<|> ( Capture "id" UUID
                        :> Summary "Delete a file"
                        :> Delete '[JSON] FileDeletionResponse
                     )
                :<|> ( FilterQueryParam FileFilter
                        :> PaginationQueryParam
                        :> Get '[JSON] [File]
                     )
                :<|> ( Capture "id" UUID
                        :> ReqBody '[JSON] UpdateFile
                        :> Summary "Update info about a file"
                        :> Put '[JSON] File
                     )
           )

endpoints :: ServerT API AppM
endpoints = filterPaths :<|> getFile :<|> deleteFile :<|> getFiles :<|> updateFile

getFile :: UUID -> AppM File
getFile =
    Repo.getFileById >=> \case
        Just file -> pure file
        _ -> throwError $ mkError NotFound "File not found"

deleteFile :: UUID -> AppM FileDeletionResponse
deleteFile fileUuid = do
    Repo.getImageByFileId fileUuid >>= \case
        Nothing -> pure ()
        Just i -> do
            Repo.deleteImage i.uuid
            st <- ask
            liftIO $ deleteImageDir st.imageDir i.uuid
    Repo.deleteFile fileUuid
    return $ FileDeletionResponse "File deleted"

getFiles :: FileFilter -> PaginationParam -> AppM [File]
getFiles ffilter page = case ffilter.directory of
    Nothing -> Repo.getFiles ffilter (toPagination page)
    Just base64Dir -> case decodeBase64Untyped base64Dir of
        Left err -> throwError $ mkError BadRequest err
        Right dir -> Repo.getFiles ffilter{directory = Just dir} (toPagination page)

updateFile :: UUID -> UpdateFile -> AppM File
updateFile fuuid dto =
    Repo.updateFile fuuid dto >>= \case
        Just file -> pure file
        _ -> throwError $ mkError NotFound "File not found"

filterPaths :: [Text] -> AppM [Text]
filterPaths filePaths
    | length filePaths > 50 = throwError $ mkError BadRequest "The list should not have more than 50 items"
    | otherwise = Repo.filterUnknownPaths filePaths
