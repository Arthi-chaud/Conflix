module Main (main) where

import Conflix.Api.Client.Models.Event
import Conflix.Common.Env
import Conflix.Common.Logger
import Conflix.Common.Mq (attachToMq, withMq)
import qualified Conflix.Matcher.Providers.Discogs as Discogs
import Control.Concurrent
import qualified Data.Aeson as Aeson
import qualified Data.Aeson.Types as Aeson
import qualified Data.Text as T

main :: IO ()
main = do
    logLevel <- readEnvMinLogLevel
    _ <- getEnvNotNull "API_URL"
    withStdoutLogger "Matcher" logLevel $ \logger -> do
        _ <- Discogs.mkApi <$> Discogs.readDiscogsSettings logger
        withMq logger $ \mq -> do
            attachToMq logger mq $ eventCallback logger
            loop

loop :: IO ()
loop = threadDelay maxBound >> loop

eventCallback :: Logger -> Aeson.Object -> IO ()
eventCallback logger payload = case parseEvent payload of
    Left err -> logBadPayload err
    Right (Created target) -> do
        logParsedEvent target
        case target.resourceType of
            Artist -> pure ()
            Package -> pure ()
            _ -> pure ()
  where
    parseEvent = Aeson.parseEither Aeson.parseJSON . Aeson.Object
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
