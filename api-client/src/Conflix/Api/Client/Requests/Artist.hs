module Conflix.Api.Client.Requests.Artist (getArtistIdByName) where

import Conflix.Api.Client.Models.IdResponse
import Conflix.Api.Client.Requests.Internal
import Conflix.Api.Client.Type
import Conflix.Common.Logger
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import qualified Data.UUID as UUID
import qualified Network.HTTP.Simple as Http

getArtistIdByName :: T.Text -> Api (Maybe UUID.UUID)
getArtistIdByName artistName = toApi $ \apiUrl logger -> do
    initReq <- Http.parseRequest (apiUrl <> "/artists")
    let req = Http.setRequestQueryString [("name", Just $ T.encodeUtf8 artistName)] initReq
    jsonRequest @[IdResponse] logger req $
        \case
            (item : _) -> return $ Just item.uuid
            _ -> Nothing <$ logSearchError logger
  where
    logSearchError logger = logger LogAttention "Failed to find artist by name" ["artist name" .= artistName]
