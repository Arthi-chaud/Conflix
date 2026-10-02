module Conflix.Matcher.Providers.Tmdb (
    -- * Provider
    Tmdb.Api (..),
    mkApi,
    Tmdb.api,

    -- * Logic
    prepareSearchTokens,
    filterSearchResults,
    normaliseMovieTitle,
    pickBestImage,

    -- * Settings,
    TmdbSettings (..),
    TmdbApiKey,
    readTmdbSettings,
) where

import Conflix.Common.Logger
import qualified Conflix.Matcher.Providers.Tmdb.Api as Tmdb
import qualified Conflix.Matcher.Providers.Tmdb.Models as Tmdb
import Conflix.Matcher.Providers.Tmdb.Settings
import Control.Applicative
import Control.Monad
import Data.Char (isDigit)
import Data.List (uncons)
import qualified Data.Text as T

mkApi :: TmdbSettings -> Logger -> Maybe Tmdb.Api
mkApi settings logger = case settings of
    TmdbDisabled -> Nothing
    TmdbEnabled apiKey -> Just (Tmdb.api apiKey logger)

prepareSearchTokens :: T.Text -> T.Text -> (T.Text, T.Text)
prepareSearchTokens artistName packageName = (artistName, normaliseMovieTitle packageName)

-- | Remove trailing year prefix
normaliseMovieTitle :: T.Text -> T.Text
normaliseMovieTitle movieName = T.strip $ removeYearSuffix movieName

removeYearSuffix :: T.Text -> T.Text
removeYearSuffix txt = maybe txt T.reverse (yearWithBrackets s <|> year s)
  where
    year :: T.Text -> Maybe T.Text
    year = nTimes (4 :: Int) (satisfies isDigit)
    yearWithBrackets = char ")" >=> (year >=> char "(")
    nTimes 0 _ = Just
    nTimes n p = p >=> nTimes (n - 1) p
    satisfies f stream = case T.uncons stream of
        Nothing -> Nothing
        Just (c, cs) -> if f c then Just cs else Nothing
    char c stream =
        if T.isPrefixOf c stream
            then Just (T.drop (T.length c) stream)
            else Nothing
    s = T.reverse txt

-- | Using the artist + package name and a list fo search results, it select the best match, if any
filterSearchResults :: T.Text -> T.Text -> [Tmdb.MovieSearchResult] -> Maybe Tmdb.MovieSearchResult
filterSearchResults _ _ = fmap fst . uncons

pickBestImage :: [Tmdb.Image] -> Maybe Tmdb.Image
pickBestImage = fmap fst . uncons
