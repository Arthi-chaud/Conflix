module Conflix.Scanner.Resources.Api.IO (apiIO) where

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
import Data.UUID (UUID)
import qualified Data.UUID as UUID
import Network.HTTP.Client
import Network.HTTP.Client.MultipartFormData
import Network.HTTP.Simple

type ApiUrl = String

newtype ReturnedResource = ReturnedResource {uuid :: UUID.UUID}
instance FromJSON ReturnedResource where
    parseJSON = withObject "API Object" $ \o -> ReturnedResource <$> o .: "id"

apiIO :: Logger IO -> ApiUrl -> Api IO
apiIO logger apiUrl =
    Api
        { submitMetadata = submitMetadata_ apiUrl logger
        , submitImage = submitImage_ apiUrl logger
        , getArtistIdByName = getArtistIdByName_ apiUrl logger
        , getPackageIdByName = getPackageIdByName_ apiUrl logger
        , filterUnknownPaths = filterUnknownPaths_ apiUrl logger
        , submitVideoFileStats = submitVideoFileStats_ apiUrl logger
        , submitChapter = submitChapter_ apiUrl logger
        , getFiles = getFiles_ apiUrl logger
        , deleteFile = deleteFile_ apiUrl logger
        , runHousekeeping = runHousekeeping_ apiUrl logger
        }

getArtistIdByName_ :: ApiUrl -> Logger IO -> T.Text -> IO (Maybe UUID.UUID)
getArtistIdByName_ apiUrl logger artistName = do
    initReq <- parseRequest (apiUrl <> "/artists")
    let req = setRequestQueryString [("name", Just $ T.encodeUtf8 artistName)] initReq
    withJSONRequest @[ReturnedResource] logger req $
        \case
            (item : _) -> return $ Just item.uuid
            _ -> Nothing <$ logSearchError
  where
    logSearchError = logger.logMessage LogAttention "Failed to find artist by name" ["artist name" .= artistName]

getPackageIdByName_ :: ApiUrl -> Logger IO -> UUID.UUID -> T.Text -> IO (Maybe UUID.UUID)
getPackageIdByName_ apiUrl logger artistId packageName = do
    initReq <- parseRequest (apiUrl <> "/packages")
    let req =
            setRequestQueryString
                [("name", Just $ T.encodeUtf8 packageName), ("artist", Just $ UUID.toASCIIBytes artistId)]
                initReq
    withJSONRequest @[ReturnedResource] logger req $
        \case
            (item : _) -> return $ Just item.uuid
            _ -> Nothing <$ logSearchError
  where
    logSearchError = logger.logMessage LogAttention "Failed to find package by name" ["package name" .= packageName, "artist id" .= artistId]

submitChapter_ :: ApiUrl -> Logger IO -> ChapterDto -> IO (Maybe UUID)
submitChapter_ apiUrl logger dto = do
    initReq <- parseRequest (apiUrl <> "/chapters")
    let req = setRequestBodyJSON dto initReq{method = "POST"}
    withJSONRequest @ReturnedResource logger req (\c -> pure $ Just c.uuid)

submitMetadata_ :: forall b. (FromJSON b) => ApiUrl -> Logger IO -> MetadataDto -> IO (Maybe b)
submitMetadata_ apiUrl logger dto = do
    initReq <- parseRequest (apiUrl <> "/register")
    let req = setRequestBodyJSON dto.toValue initReq{method = "POST"}
    withJSONRequest logger req (pure . Just)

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

filterUnknownPaths_ :: ApiUrl -> Logger IO -> [T.Text] -> IO (Maybe [T.Text])
filterUnknownPaths_ apiUrl logger filePaths = do
    initReq <- parseRequest (apiUrl <> "/files/filter-unknown")
    let req = setRequestBodyJSON filePaths initReq
    withJSONRequest logger req pure

submitVideoFileStats_ :: ApiUrl -> Logger IO -> UUID.UUID -> VideoFileStatsDto -> IO Bool
submitVideoFileStats_ apiUrl logger fileId dto = do
    initReq <- parseRequest (apiUrl <> "/files/" <> UUID.toString fileId)
    let req = setRequestBodyJSON dto initReq{method = "PUT"}
    fromMaybe False <$> withJSONRequest @Object logger req (const $ pure $ Just True)

getFiles_ :: ApiUrl -> Logger IO -> Page -> IO [File]
getFiles_ apiUrl logger (Page pageIdx) = do
    req <- parseRequest (apiUrl <> "/files?take=20&skip=" <> show (pageIdx * 30))
    fromMaybe [] <$> withJSONRequest logger req pure

deleteFile_ :: ApiUrl -> Logger IO -> UUID -> IO ()
deleteFile_ apiUrl logger fileId = do
    initReq <- parseRequest (apiUrl <> "/files/" <> UUID.toString fileId)
    let req = initReq{method = "DELETE"}
    withEmptyResponseRequest logger req

runHousekeeping_ :: ApiUrl -> Logger IO -> IO ()
runHousekeeping_ apiUrl logger = do
    initReq <- parseRequest (apiUrl <> "/housekeeping")
    let req = initReq{method = "POST"}
    withEmptyResponseRequest logger req

withEmptyResponseRequest :: Logger IO -> Request -> IO ()
withEmptyResponseRequest logger req = do
    res <- Network.HTTP.Simple.httpNoBody req
    let statusCode = getResponseStatusCode res
    when (statusCode >= 400) $
        logBadRequest logger (object ["status code" .= statusCode])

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
