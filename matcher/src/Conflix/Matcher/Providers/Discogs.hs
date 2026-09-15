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

import Conflix.Common.Logger
import qualified Conflix.Matcher.Providers.Discogs.Features as Features
import qualified Conflix.Matcher.Providers.Discogs.Models as Discogs
import Conflix.Matcher.Providers.Discogs.Settings
import qualified Data.ByteString as BS
import qualified Data.Text as T

data Discogs = Discogs
    { getArtistByName :: T.Text -> IO (Maybe Discogs.Artist)
    , getArtistImage :: Discogs.Artist -> IO (Maybe BS.ByteString)
    , getArtistDescription :: Discogs.Artist -> Maybe T.Text
    }

mkDiscogs :: DiscogsSettings -> Logger -> Maybe Discogs
mkDiscogs settings logger = case settings of
    DiscogsDisabled -> Nothing
    DiscogsEnabled apiKey -> Just (discogs apiKey logger)

discogs :: DiscogsApiKey -> Logger -> Discogs
discogs apiKey logger =
    Discogs
        { getArtistByName = Features.getArtistByName apiKey logger
        , getArtistImage = Features.getArtistImage apiKey logger
        , getArtistDescription = Features.getArtistDescription
        }
