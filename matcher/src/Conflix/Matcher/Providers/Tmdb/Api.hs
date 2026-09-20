module Conflix.Matcher.Providers.Tmdb.Api (
    Api (..),
    api,
) where

import Conflix.Common.Logger
import qualified Conflix.Matcher.Providers.Tmdb.Models as Tmdb
import Conflix.Matcher.Providers.Tmdb.Settings
import Control.Exception
import qualified Data.Aeson as Aeson
import Data.Bifunctor
import qualified Data.ByteString.Char8 as BS
import Data.Functor
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import qualified Network.HTTP.Client as HTTP
import qualified Network.HTTP.Simple as HTTP

data Api = Api
    { searchMovie :: T.Text -> T.Text -> IO [Tmdb.MovieSearchResult]
    , getMovie :: Tmdb.Id -> IO (Maybe Tmdb.Movie)
    , getImage :: Tmdb.Image -> IO (Maybe BS.ByteString)
    }

api :: TmdbApiKey -> Logger -> Api
api apiKey logger =
    Api
        { searchMovie = searchMovie_ apiKey logger
        , getMovie = getMovie_ apiKey logger
        , getImage = getImage_ apiKey logger
        }

getMovie_ ::
    TmdbApiKey ->
    Logger ->
    Tmdb.Id ->
    IO (Maybe Tmdb.Movie)
getMovie_ apiKey logger movieId =
    fetchJSON
        apiKey
        logger
        ("/movie/" <> show movieId)
        [("append_to_response", "images")]

getImage_ ::
    TmdbApiKey ->
    Logger ->
    Tmdb.Image ->
    IO (Maybe BS.ByteString)
getImage_ apiKey logger image =
    fetch_
        apiKey
        logger
        TmdbImage
        (T.unpack image.filePath)
        [("append_to_response", "images")]

searchMovie_ ::
    TmdbApiKey ->
    Logger ->
    -- | Artist Name
    T.Text ->
    -- | Movie Name
    T.Text ->
    IO [Tmdb.MovieSearchResult]
searchMovie_ apiKey logger artistName movieName =
    maybe [] (.results)
        <$> fetchJSON @(Tmdb.Page Tmdb.MovieSearchResult)
            apiKey
            logger
            "/search/movie"
            [ ("query", T.encodeUtf8 $ artistName <> ": " <> movieName)
            , ("page", "1")
            , ("include_adult", "false")
            , ("language", "en-US")
            ]

fetchJSON ::
    (Aeson.FromJSON a) =>
    TmdbApiKey ->
    Logger ->
    -- | Endpoint
    String ->
    [(BS.ByteString, BS.ByteString)] ->
    IO (Maybe a)
fetchJSON apiKey logger route queryParams = do
    fetch_ apiKey logger TmdbApi route queryParams
        >>= maybe
            (pure Nothing)
            ( \bs ->
                case Aeson.eitherDecodeStrict bs of
                    Left parseError -> Nothing <$ logResponseParseError parseError
                    Right res -> pure $ Just res
            )
  where
    logResponseParseError parseError =
        logger
            LogAttention
            "Failed to parse JSON response"
            ["error" .= parseError]

data TmdbHost = TmdbApi | TmdbImage

fetch_ ::
    TmdbApiKey ->
    Logger ->
    TmdbHost ->
    -- | Endpoint
    String ->
    [(BS.ByteString, BS.ByteString)] ->
    IO (Maybe BS.ByteString)
fetch_ apiKey logger host route queryParams = do
    eres <- try @IOException $ do
        req <-
            HTTP.parseRequest (hostStr <> route)
                <&> HTTP.setQueryString (second Just <$> ("api_key", BS.pack apiKey) : queryParams)
        res <- HTTP.httpBS req
        let bs = HTTP.getResponseBody res
        if HTTP.getResponseStatusCode res >= 400
            then Nothing <$ logBadRequest bs
            else pure $ Just bs

    case eres of
        Right res -> pure res
        Left err ->
            Nothing
                <$ logger LogAttention "Failed to fetch from TMDB" ["error" .= displayException err]
  where
    hostStr = case host of
        TmdbApi -> "https://api.themoviedb.org/3"
        TmdbImage -> "https://image.tmdb.org/t/p/original"
    logBadRequest parseError =
        logger
            LogAttention
            "Invalid request"
            ["error" .= BS.unpack parseError]
