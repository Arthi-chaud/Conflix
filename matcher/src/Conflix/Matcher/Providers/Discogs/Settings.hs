module Conflix.Matcher.Providers.Discogs.Settings (
    DiscogsSettings (..),
    DiscogsApiKey,
    readDiscogsSettings,
) where

import Conflix.Common.Env
import Conflix.Common.Logger
import Conflix.Matcher.Providers.Internal

type DiscogsApiKey = String

data DiscogsSettings
    = DiscogsDisabled
    | DiscogsEnabled DiscogsApiKey
    deriving stock (Eq, Show)

readDiscogsSettings :: Logger -> IO DiscogsSettings
readDiscogsSettings logger = do
    isEnabled <- readProviderToggleEnvVar "DISCOGS"
    logProviderEnabled "Discogs" isEnabled logger
    if isEnabled
        then pure DiscogsDisabled
        else DiscogsEnabled <$> getEnvNotNull "DISCOGS_API_KEY"
