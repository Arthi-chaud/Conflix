module Main (main) where

import Conflix.Common.Env
import Conflix.Common.Logger
import Conflix.Common.Mq (attachToMq, withMq)
import qualified Conflix.Matcher.Providers.Discogs as Discogs
import Control.Concurrent

main :: IO ()
main = do
    logLevel <- readEnvMinLogLevel
    _ <- getEnvNotNull "API_URL"
    withStdoutLogger "Matcher" logLevel $ \logger -> do
        _ <- Discogs.mkApi <$> Discogs.readDiscogsSettings logger
        withMq logger $ \mq -> do
            attachToMq logger mq $ \obj -> do
                logger LogInfo "Received message" ["data" .= obj]
            threadDelay maxBound
