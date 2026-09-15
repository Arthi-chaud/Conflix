module Conflix.Matcher.Providers.Discogs.Features (getArtistByName) where

import Conflix.Common.Logger
import qualified Conflix.Matcher.Providers.Discogs.Models as Discogs
import Conflix.Matcher.Providers.Discogs.Settings
import Control.Exception
import Control.Monad.Trans.Class
import Control.Monad.Trans.Maybe
import Control.Monad.Trans.Reader
import qualified Data.Aeson as Aeson
import qualified Data.Aeson.Types as Aeson
import Data.Bifunctor
import qualified Data.ByteString as BS
import Data.List (find)
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import qualified Network.HTTP.Client as HTTP
import qualified Network.HTTP.Simple as HTTP
import qualified Text.Slugify as Slugify

type Discogs = MaybeT (ReaderT (DiscogsApiKey, Logger) IO)

{-# INLINE runDiscogs #-}
runDiscogs :: DiscogsApiKey -> Logger -> Discogs a -> IO (Maybe a)
runDiscogs apiKey logger discogs = runReaderT (runMaybeT discogs) (apiKey, logger)

{-# INLINE mkDiscogs #-}
mkDiscogs :: IO (Maybe a) -> Discogs a
mkDiscogs action = MaybeT $ lift action

instance MonadLog Discogs where
    logMessage lvl msg pairs = do
        logger <- lift $ asks snd
        lift $ lift $ logger lvl msg pairs

getArtistByName :: DiscogsApiKey -> Logger -> T.Text -> IO (Maybe Discogs.Artist)
getArtistByName apiKey logger artistName = runDiscogs apiKey logger $ do
    search <-
        fetch_ @(Discogs.SearchResults Discogs.ArtistSearchResult)
            "/database/search"
            [("q", T.encodeUtf8 artistName), ("type", "artist")]
    let artistSlug = slugify artistName
    hit <- case find (\a -> slugify a.title == artistSlug) search.results of
        Just a -> pure a
        Nothing -> do
            logMessage LogTrace "No matching artist found" ["artist" .= artistName]
            hoistMaybe Nothing
    fetch_ @Discogs.Artist
        ("/artists/" <> show hit.id)
        []
  where
    -- NOTE: The 'replace' is to support '&' and 'and' interchange-ably
    slugify = T.replace "-and-" "-" . Slugify.slugify

fetch_ :: (Aeson.FromJSON a) => String -> [(BS.ByteString, BS.ByteString)] -> Discogs a
fetch_ url queryParams = do
    logger <- lift $ asks snd
    mkDiscogs $ do
        eres <- try @IOException $ do
            initReq <- HTTP.parseRequest ("https://api.discogs.com" <> url)
            let req =
                    HTTP.setQueryString
                        (second Just <$> queryParams)
                        ( initReq
                            { HTTP.requestHeaders = headers
                            }
                        )
            res <- HTTP.httpJSONEither req
            case HTTP.responseBody res of
                Left parseError -> Nothing <$ logResponseParseError logger (displayException parseError)
                Right json -> do
                    if HTTP.getResponseStatusCode res > 200
                        then Nothing <$ logBadRequest logger json
                        else case Aeson.parseEither Aeson.parseJSON json of
                            Right responseDto -> return $ Just responseDto
                            Left parseError -> Nothing <$ logResponseParseError logger parseError
        case eres of
            Right res -> pure res
            Left err -> Nothing <$ logger LogAttention "Failed to fetch from Discogs" ["error" .= displayException err]
  where
    logResponseParseError logger parseError =
        logger
            LogAttention
            "Failed to parse JSON response"
            ["error" .= parseError]
    logBadRequest logger parseError =
        logger
            LogAttention
            "Invalid request"
            ["error" .= parseError]
    headers =
        [ ("Accept-Encoding", "gzip")
        , ("Accept", "application/vnd.discogs.v2.plaintext+json")
        , ("User-Agent", "Conflix Matcher/v0.0.1")
        ]
