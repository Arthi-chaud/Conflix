module Conflix.Api.Client.Requests.Package (
    getPackageIdByName,
    getPackage,
    updatePackage,
    postPackageMetadata,
) where

import Conflix.Api.Client.Models.IdResponse
import Conflix.Api.Client.Models.Models
import Conflix.Api.Client.Requests.Internal
import Conflix.Api.Client.Type
import Conflix.Common.Logger
import Data.Aeson (object)
import Data.Functor
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import Data.Time (UTCTime)
import qualified Data.UUID as UUID
import qualified Network.HTTP.Client as Http
import qualified Network.HTTP.Simple as Http

getPackageIdByName :: UUID.UUID -> T.Text -> Api (Maybe UUID.UUID)
getPackageIdByName artistId packageName = toApi $ \apiUrl logger -> do
    initReq <- Http.parseRequest (apiUrl <> "/packages")
    let req =
            Http.setRequestQueryString
                [("name", Just $ T.encodeUtf8 packageName), ("artist", Just $ UUID.toASCIIBytes artistId)]
                initReq
    jsonRequest @[IdResponse] logger req $
        \case
            (item : _) -> return $ Just item.uuid
            _ -> Nothing <$ logSearchError logger
  where
    logSearchError logger = logger LogAttention "Failed to find package by name" ["package name" .= packageName, "artist id" .= artistId]

getPackage :: UUID.UUID -> Api (Maybe Package)
getPackage packageId = toApi $ \apiUrl logger -> do
    req <-
        Http.parseRequest
            ( apiUrl
                <> "/packages/"
                <> UUID.toString packageId
                <> "?with=artist,poster,banner,logo,backdrop"
            )
    jsonRequest logger req (pure . Just)

updatePackage :: UUID.UUID -> UTCTime -> Api ()
updatePackage packageId releaseDate = toApi $ \apiUrl logger -> do
    req <-
        Http.parseRequest
            ( apiUrl
                <> "/packages/"
                <> UUID.toString packageId
            )
            <&> (\req -> Http.setRequestBodyJSON (object ["release_date" .= releaseDate]) req{Http.method = "PUT"})
    emptyResponseRequest logger req

postPackageMetadata :: UUID.UUID -> PackageMetadataDto -> Api ()
postPackageMetadata packageId dto = toApi $ \apiUrl logger -> do
    req <-
        Http.parseRequest
            ( apiUrl
                <> "/packages/"
                <> UUID.toString packageId
                <> "/metadata"
            )
            <&> (\req -> Http.setRequestBodyJSON dto req{Http.method = "POST"})
    emptyResponseRequest logger req
