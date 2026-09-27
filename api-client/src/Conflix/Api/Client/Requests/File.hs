module Conflix.Api.Client.Requests.File (
    getFiles,
    deleteFile,
    filterUnknownPaths,

    -- * Response
    File (..),
) where

import Conflix.Api.Client.Models.Page
import Conflix.Api.Client.Requests.Internal
import Conflix.Api.Client.Type
import Data.Aeson ((.:))
import qualified Data.Aeson as Aeson
import Data.Maybe
import qualified Data.Text as T
import Data.UUID
import qualified Data.UUID as UUID
import qualified Network.HTTP.Client as Http
import qualified Network.HTTP.Simple as Http

data File = File {uuid :: UUID, path :: T.Text}

instance Aeson.FromJSON File where
    parseJSON = Aeson.withObject "File" $ \o ->
        File <$> o .: "id" <*> o .: "path"

getFiles :: Page -> Api [File]
getFiles (Page pageIdx) = toApi $ \apiUrl logger -> do
    req <- Http.parseRequest (apiUrl <> "/files?take=20&skip=" <> show (pageIdx * 30))
    fromMaybe [] <$> jsonRequest logger req pure

deleteFile :: UUID -> Api ()
deleteFile fileId = toApi $ \apiUrl logger -> do
    initReq <- Http.parseRequest (apiUrl <> "/files/" <> UUID.toString fileId)
    let req = initReq{Http.method = "DELETE"}
    emptyResponseRequest logger req

filterUnknownPaths :: [T.Text] -> Api (Maybe [T.Text])
filterUnknownPaths filePaths = toApi $ \apiUrl logger -> do
    initReq <- Http.parseRequest (apiUrl <> "/files/filter-unknown")
    let req = Http.setRequestBodyJSON filePaths initReq
    jsonRequest logger req pure
