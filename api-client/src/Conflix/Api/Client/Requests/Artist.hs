module Conflix.Api.Client.Requests.Artist (getArtistIdByName, getArtist, postArtistMetadata) where

import Conflix.Api.Client.Models.IdResponse
import Conflix.Api.Client.Models.Models
import Conflix.Api.Client.Requests.Internal
import Conflix.Api.Client.Type
import Conflix.Common.Logger
import Data.Functor
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import qualified Data.UUID as UUID
import qualified Network.HTTP.Client as Http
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

getArtist :: UUID.UUID -> Api (Maybe Artist)
getArtist artistId = toApi $ \apiUrl logger -> do
    req <-
        Http.parseRequest
            ( apiUrl
                <> "/artists/"
                <> UUID.toString artistId
                <> "?with=image"
            )
    jsonRequest logger req (pure . Just)

postArtistMetadata :: UUID.UUID -> ArtistMetadataDto -> Api ()
postArtistMetadata artistId dto = toApi $ \apiUrl logger -> do
    req <-
        Http.parseRequest
            ( apiUrl
                <> "/artists/"
                <> UUID.toString artistId
                <> "/metadata"
            )
            <&> (\req -> Http.setRequestBodyJSON dto req{Http.method = "POST"})
    emptyResponseRequest logger req
