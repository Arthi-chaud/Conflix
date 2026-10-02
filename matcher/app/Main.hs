module Main (main) where

import Conflix.Api.Client.Models.Event
import Conflix.Api.Client.Type (ApiUrl)
import Conflix.Common.Env
import Conflix.Common.Logger
import Conflix.Common.Mq (attachToMq, withMq)
import Conflix.Matcher.Match.Artist
import Conflix.Matcher.Match.Package
import Conflix.Matcher.Match.Type
import qualified Conflix.Matcher.Providers.Discogs as Discogs
import qualified Conflix.Matcher.Providers.Tmdb as Tmdb
import Control.Concurrent
import qualified Data.Aeson as Aeson
import qualified Data.Aeson.Types as Aeson
import qualified Data.Text as T

main :: IO ()
main = do
    logLevel <- readEnvMinLogLevel
    apiUrl <- getEnvNotNull "API_URL"
    withStdoutLogger "Matcher" logLevel $ \logger -> do
        discogs <- Discogs.mkApi <$> Discogs.readDiscogsSettings logger
        tmdb <- Tmdb.mkApi <$> Tmdb.readTmdbSettings logger
        withMq logger $ \mq -> do
            attachToMq logger mq $ eventCallback apiUrl logger (discogs logger) (tmdb logger)
            loop

loop :: IO ()
loop = threadDelay maxBound >> loop

eventCallback ::
    ApiUrl ->
    Logger ->
    Maybe Discogs.Api ->
    Maybe Tmdb.Api ->
    Aeson.Object ->
    IO ()
eventCallback apiUrl logger discogsProvider tmdbProvider payload =
    case parseEvent payload of
        Left err -> logBadPayload err
        Right (Created target) -> do
            logParsedEvent target
            case target.resourceType of
                Artist ->
                    runMatch (runArtistMatch target.uuid) matchState >>= \case
                        Left err -> logMatchFail err
                        Right () -> pure ()
                Package ->
                    runMatch (runPackageMatch target.uuid) matchState >>= \case
                        Left err -> logMatchFail err
                        Right () -> pure ()
                _ -> pure ()
  where
    matchState = MatchState apiUrl logger discogsProvider tmdbProvider
    parseEvent = Aeson.parseEither Aeson.parseJSON . Aeson.Object
    logMatchFail ProviderDisabled = pure ()
    logMatchFail matchError =
        logger
            LogAttention
            "Matching failed"
            [ "reason" .= case matchError of
                ApiFetchFailed -> "Request to Api failed" :: T.Text
                NoMatchingResult -> "No results found"
                ProviderFetchFailed -> "Request to provider failed"
            ]
    logParsedEvent target =
        logger
            LogTrace
            "Received event"
            [ "event type" .= ("created" :: T.Text)
            , "resource name" .= target.name
            , "resource type" .= show target.resourceType
            ]
    logBadPayload err =
        logger LogAttention "Failed to parse event from MQ" ["err" .= err]
