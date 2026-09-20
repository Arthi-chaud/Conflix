{- HLINT ignore "Redundant id" -}
module Conflix.Matcher.Providers.Discogs.Api (
    Api (..),
    api,
    searchArtist_,
    getArtist_,
    getImage_,
) where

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
import qualified Data.ByteString.Char8 as BS
import Data.Maybe
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import qualified Network.HTTP.Client as HTTP
import qualified Network.HTTP.Simple as HTTP

data Api = Api
    { searchArtist :: T.Text -> IO [Discogs.ArtistSearchResult]
    , getArtist :: Discogs.Id -> IO (Maybe Discogs.Artist)
    , getImage :: Discogs.Image -> IO (Maybe BS.ByteString)
    }

api :: DiscogsApiKey -> Logger -> Api
api apiKey logger =
    Api
        { searchArtist = searchArtist_ apiKey logger
        , getArtist = getArtist_ apiKey logger
        , getImage = getImage_ apiKey logger
        }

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

searchArtist_ :: DiscogsApiKey -> Logger -> T.Text -> IO [Discogs.ArtistSearchResult]
searchArtist_ apiKey logger artistName =
    fmap (fromMaybe []) <$> runDiscogs apiKey logger $ do
        search <-
            fetch_ @(Discogs.SearchResults Discogs.ArtistSearchResult)
                "/database/search"
                [("q", T.encodeUtf8 artistName), ("type", "artist")]
        return search.results

getArtist_ :: DiscogsApiKey -> Logger -> Discogs.Id -> IO (Maybe Discogs.Artist)
getArtist_ apiKey logger aId =
    runDiscogs apiKey logger $
        fetch_ @Discogs.Artist ("/artists/" <> show aId) []

getImage_ :: DiscogsApiKey -> Logger -> Discogs.Image -> IO (Maybe BS.ByteString)
getImage_ apiKey logger image = runDiscogs apiKey logger $ do
    eImageBs <- lift $ lift $ try @IOException $ do
        initReq <- HTTP.parseRequest (T.unpack image.url)
        let req = initReq{HTTP.requestHeaders = headers apiKey}
        res <- HTTP.httpBS req
        return $ HTTP.responseBody res
    case eImageBs of
        Right imageBs -> pure imageBs
        Left err -> do
            logMessage LogAttention "Failed to get image from Discogs" ["error" .= displayException err]
            hoistMaybe Nothing

fetch_ :: (Aeson.FromJSON a) => String -> [(BS.ByteString, BS.ByteString)] -> Discogs a
fetch_ url queryParams = do
    (apiKey, logger) <- lift ask
    mkDiscogs $ do
        eres <- try @IOException $ do
            initReq <- HTTP.parseRequest ("https://api.discogs.com" <> url)
            let req =
                    HTTP.setQueryString
                        (second Just <$> queryParams)
                        ( initReq
                            { HTTP.requestHeaders = headers apiKey
                            }
                        )
            res <- HTTP.httpLBS req
            case Aeson.eitherDecode (HTTP.responseBody res) of
                Left parseError -> Nothing <$ logResponseParseError logger parseError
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

{-# INLINE headers #-}
headers :: DiscogsApiKey -> HTTP.RequestHeaders
headers apiKey =
    [ ("Accept-Encoding", "gzip")
    , ("Accept", "application/vnd.discogs.v2.plaintext+json")
    , ("User-Agent", "Conflix Matcher/v0.0.1")
    , ("Authorization", "Discogs token=" <> BS.pack apiKey)
    ]
