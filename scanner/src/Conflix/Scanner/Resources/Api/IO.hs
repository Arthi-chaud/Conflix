module Conflix.Scanner.Resources.Api.IO (apiIO) where

import Conflix.Scanner.Resources.Api.Dto
import Conflix.Scanner.Resources.Api.Type
import Conflix.Scanner.Resources.Logger.Type
import Control.Exception (Exception (displayException))
import Data.Aeson.Types as Aeson
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import qualified Data.UUID as UUID
import Network.HTTP.Simple

type ApiUrl = String

apiIO :: Logger IO -> ApiUrl -> Api IO
apiIO logger apiUrl = Api{..}
  where
    -- TODO: DRY and make this more elegant
    getArtistIdByName artistName = do
        initReq <- parseRequest (apiUrl <> "/artists")
        let req = setRequestQueryString [("name", Just $ T.encodeUtf8 artistName)] initReq
        withJSONRequest req $
            \case
                (item : _) -> case parseMaybe (.: "id") item of
                    Nothing ->
                        Nothing
                            <$ logger.logMessage LogAttention "Failed to parse artist's id" ["object" .= item, "field name" .= ("id" :: T.Text)]
                    Just artistId -> pure $ Just artistId
                _ ->
                    Nothing
                        <$ logger.logMessage LogAttention "Failed to find artist by name" ["artist name" .= artistName]

    getPackageIdByName artistId packageName = do
        initReq <- parseRequest (apiUrl <> "/packages")
        let req = setRequestQueryString [("name", Just $ T.encodeUtf8 packageName), ("artist", Just $ UUID.toASCIIBytes artistId)] initReq
        withJSONRequest req $
            \case
                (item : _) -> case parseMaybe (.: "id") item of
                    Nothing ->
                        Nothing
                            <$ logger.logMessage LogAttention "Failed to parse artist's id" ["object" .= item, "field name" .= ("id" :: T.Text)]
                    Just packageId -> pure $ Just packageId
                _ ->
                    Nothing
                        <$ logger.logMessage LogAttention "Failed to find package by name" ["package name" .= packageName, "artist id" .= artistId]

    submitMetadata dto = do
        initReq <- parseRequest (apiUrl <> "/register")
        let req = setRequestBodyJSON dto.toValue $ setRequestMethod "POST" initReq
        withJSONRequest req (pure . Just)

    withJSONRequest :: (FromJSON a) => Request -> (a -> IO (Maybe b)) -> IO (Maybe b)
    withJSONRequest req action = do
        res <- httpJSONEither req
        case getResponseBody res of
            Left parseError ->
                Nothing
                    <$ logger.logMessage
                        LogAttention
                        "Failed to parse API response"
                        ["error" .= displayException parseError, "status_code" .= getResponseStatusCode res]
            Right json -> do
                if getResponseStatusCode res /= 201
                    then
                        Nothing
                            <$ logger.logMessage
                                LogAttention
                                "Failed to push metadata to API"
                                ["error" .= json]
                    else do
                        case Aeson.parseEither parseJSON json of
                            Right responseDto -> action responseDto
                            Left parseError -> do
                                Nothing
                                    <$ logger.logMessage
                                        LogAttention
                                        "Failed to parse registration response"
                                        ["error" .= parseError]
