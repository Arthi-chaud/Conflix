module Conflix.Matcher.Providers.Discogs (
    -- * Api
    Api.Api (..),
    Api.api,
    mkApi,

    -- * Methods
    artistDescription,
    filterSearchResults,
    getArtistImage,

    -- * Settings,
    DiscogsSettings (..),
    DiscogsApiKey,
    readDiscogsSettings,
) where

import Conflix.Common.Logger
import qualified Conflix.Matcher.Providers.Discogs.Api as Api
import qualified Conflix.Matcher.Providers.Discogs.Models as Discogs
import Conflix.Matcher.Providers.Discogs.Settings
import Data.List (find, sortBy, uncons)
import qualified Data.Text as T
import qualified Text.Slugify as Slugify

mkApi :: DiscogsSettings -> Logger -> Maybe Api.Api
mkApi settings logger = case settings of
    DiscogsDisabled -> Nothing
    DiscogsEnabled apiKey -> Just (Api.api apiKey logger)

{-# INLINE artistDescription #-}
artistDescription :: Discogs.Artist -> Maybe T.Text
artistDescription = (.profile)

-- | Using the artist's name and a list fo search results, it select the best match, if any
filterSearchResults :: T.Text -> [Discogs.ArtistSearchResult] -> Maybe Discogs.ArtistSearchResult
filterSearchResults artistName = find (\a -> slugify a.title == artistSlug)
  where
    artistSlug = slugify artistName
    -- NOTE: The 'replace' is to support '&' and 'and' interchange-ably
    slugify = T.replace "-and-" "-" . Slugify.slugify

-- | Select 'best' artist avatar, using its aspect ratio
getArtistImage :: Discogs.Artist -> Maybe Discogs.Image
getArtistImage Discogs.Artist{images} = fst <$> uncons (sortBy (\a b -> rankByAspectRatio a `compare` rankByAspectRatio b) images)
  where
    rankByAspectRatio = (\r -> abs (r - (2 / 3))) . imageAspectRatio
    imageAspectRatio :: Discogs.Image -> Double
    imageAspectRatio image =
        if image.height == 0
            then 1
            else fromIntegral image.width / fromIntegral image.height
