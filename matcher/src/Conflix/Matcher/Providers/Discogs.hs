module Conflix.Matcher.Providers.Discogs (
    -- * Provider
    Discogs,
    mkDiscogs,
    discogs,

    -- * Settings,
    DiscogsSettings (..),
    DiscogsApiKey,
    readDiscogsSettings,
) where

import Conflix.Common.Env (getEnvNotNull)
import Conflix.Common.Logger
import Conflix.Matcher.Providers.Internal
import qualified Data.ByteString as BS
import qualified Data.Text as T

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

data DiscogsArtist
data Discogs = Discogs
    { getArtistByName :: T.Text -> IO (Maybe DiscogsArtist)
    , getArtistImage :: DiscogsArtist -> IO (Maybe BS.ByteString)
    , getArtistDescription :: DiscogsArtist -> Maybe T.Text
    }

mkDiscogs :: DiscogsSettings -> Maybe Discogs
mkDiscogs = \case
    DiscogsDisabled -> Nothing
    DiscogsEnabled apiKey -> Just (discogs apiKey)

discogs :: DiscogsApiKey -> Discogs
discogs _ = Discogs{..}
