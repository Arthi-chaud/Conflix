module Conflix.Matcher.Providers.Tmdb.Settings (
    TmdbSettings (..),
    TmdbApiKey,
    readTmdbSettings,
) where

import Conflix.Common.Env
import Conflix.Common.Logger
import Conflix.Matcher.Providers.Internal

type TmdbApiKey = String

data TmdbSettings
    = TmdbDisabled
    | TmdbEnabled TmdbApiKey
    deriving stock (Eq, Show)

readTmdbSettings :: Logger -> IO TmdbSettings
readTmdbSettings logger = do
    isEnabled <- readProviderToggleEnvVar "TMDB"
    logProviderEnabled "Tmdb" isEnabled logger
    if isEnabled
        then pure TmdbDisabled
        else TmdbEnabled <$> getEnvNotNull "TMDB_API_KEY"
