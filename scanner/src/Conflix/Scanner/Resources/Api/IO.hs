module Conflix.Scanner.Resources.Api.IO (apiIO) where

import qualified Conflix.Api.Client.Requests.Artist as ApiClient
import qualified Conflix.Api.Client.Requests.Chapter as ApiClient
import qualified Conflix.Api.Client.Requests.File as ApiClient
import qualified Conflix.Api.Client.Requests.Housekeeping as ApiClient
import qualified Conflix.Api.Client.Requests.Package as ApiClient
import qualified Conflix.Api.Client.Requests.Registration as ApiClient
import qualified Conflix.Api.Client.Type as ApiClient
import Conflix.Scanner.Metadata.Type (ImageType (..))
import Conflix.Scanner.Resources.Api.Dto
import Conflix.Scanner.Resources.Api.Type
import Conflix.Scanner.Resources.Logger.Type
import Control.Exception (Exception (displayException))
import Control.Monad
import Data.Aeson.Types as Aeson
import Data.Maybe (fromMaybe)
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import qualified Data.UUID as UUID
import Network.HTTP.Client
import Network.HTTP.Client.MultipartFormData
import Network.HTTP.Simple

type ApiUrl = String

apiIO :: Logger IO -> ApiUrl -> Api IO
apiIO logger apiUrl =
    Api
        { submitMetadata = withApi . ApiClient.submitMetadata
        , submitImage = submitImage_ apiUrl logger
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

submitImage_ :: ApiUrl -> Logger IO -> ImageUploadDto -> IO ()
submitImage_ apiUrl logger ImageUploadDto{..} = do
    initReq <- parseRequest (apiUrl <> "/images")
    req <- formDataBody formData initReq{method = "POST"}
    void $ withJSONRequest @Object logger req (const $ pure (Just ()))
  where
    formData = fileField : textFields
    fileField = case sourceFile of
        Left fp -> partFile "image" (T.unpack fp)
        Right bs -> partFileRequestBody "image" "dummy.jpeg" $ RequestBodyBS bs
    textFields =
        foldr
            (\(fieldName, fieldValue) -> (partBS fieldName (T.encodeUtf8 fieldValue) :))
            []
            ( [
                  ( "resource_type"
                  , case targetType of
                        Artist -> "artist"
                        Package -> "package"
                        Movie -> "movie"
                        Extra -> "extra"
                        Chapter -> "chapter"
                  )
              , ("resource_id", UUID.toText targetId)
              ,
                  ( "image_type"
                  , case imageType of
                        Banner -> "banner"
                        Poster -> "poster"
                        Thumbnail -> "thumbnail"
                        ArtistAvatar -> "avatar"
                  )
              ]
                ++ either (pure . ("image_path",)) (const []) sourceFile
            )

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
