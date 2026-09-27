module Conflix.Scanner.Resources.Api.IO (apiIO) where

import qualified Conflix.Api.Client.Requests.Artist as ApiClient
import qualified Conflix.Api.Client.Requests.Chapter as ApiClient
import qualified Conflix.Api.Client.Requests.File as ApiClient
import qualified Conflix.Api.Client.Requests.Housekeeping as ApiClient
import qualified Conflix.Api.Client.Requests.Image as ApiClient
import qualified Conflix.Api.Client.Requests.Package as ApiClient
import qualified Conflix.Api.Client.Requests.Registration as ApiClient
import qualified Conflix.Api.Client.Type as ApiClient
import Conflix.Scanner.Resources.Api.Dto
import Conflix.Scanner.Resources.Api.Type
import Conflix.Scanner.Resources.Logger.Type
import Control.Exception (Exception (displayException))
import Data.Aeson.Types as Aeson
import Data.Maybe (fromMaybe)
import qualified Data.UUID as UUID
import Network.HTTP.Client
import Network.HTTP.Simple

type ApiUrl = String

apiIO :: Logger IO -> ApiUrl -> Api IO
apiIO logger apiUrl =
    Api
        { submitMetadata = withApi . ApiClient.submitMetadata
        , submitImage = withApi . ApiClient.submitImage
        , getArtistIdByName = withApi . ApiClient.getArtistIdByName
        , getPackageIdByName = \packageName artistId ->
            withApi $ ApiClient.getPackageIdByName packageName artistId
        , filterUnknownPaths = withApi . ApiClient.filterUnknownPaths
        , submitVideoFileStats = submitVideoFileStats_ apiUrl logger
        , submitChapter = withApi . ApiClient.submitChapter
        , getFiles = withApi . ApiClient.getFiles
        , deleteFile = withApi . ApiClient.deleteFile
        , runHousekeeping = withApi ApiClient.runHousekeeping
        }
  where
    withApi :: ApiClient.Api a -> IO a
    withApi f = ApiClient.runApi f apiUrl logger.logMessage

submitVideoFileStats_ :: ApiUrl -> Logger IO -> UUID.UUID -> VideoFileStatsDto -> IO Bool
submitVideoFileStats_ apiUrl logger fileId dto = do
    initReq <- parseRequest (apiUrl <> "/files/" <> UUID.toString fileId)
    let req = setRequestBodyJSON dto initReq{method = "PUT"}
    fromMaybe False <$> withJSONRequest @Object logger req (const $ pure $ Just True)

withJSONRequest :: (FromJSON a) => Logger IO -> Request -> (a -> IO (Maybe b)) -> IO (Maybe b)
withJSONRequest logger req action = do
    res <- httpJSONEither req
    case getResponseBody res of
        Left parseError -> Nothing <$ logJsonParseError parseError res
        Right json -> do
            if getResponseStatusCode res >= 400
                then Nothing <$ logBadRequest logger json
                else case Aeson.parseEither parseJSON json of
                    Right responseDto -> action responseDto
                    Left parseError -> Nothing <$ logResponseParseError parseError
  where
    logJsonParseError parseError res =
        logger.logMessage
            LogAttention
            "Failed to parse API response"
            ["error" .= displayException parseError, "status_code" .= getResponseStatusCode res]
    logResponseParseError parseError =
        logger.logMessage
            LogAttention
            "Failed to parse registration response"
            ["error" .= parseError]

logBadRequest :: Logger IO -> Value -> IO ()
logBadRequest logger json =
    logger.logMessage
        LogAttention
        "Invalid or bad request"
        ["error" .= json]
