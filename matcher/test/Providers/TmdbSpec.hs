module Providers.TmdbSpec (spec) where

import Conflix.Common.Logger
import Conflix.Matcher.Providers.Tmdb (Api (searchMovie))
import qualified Conflix.Matcher.Providers.Tmdb as Tmdb
import qualified Conflix.Matcher.Providers.Tmdb.Models as Tmdb
import Control.Monad
import Data.Functor
import qualified Data.Text as T
import Data.Time.Calendar.OrdinalDate (fromOrdinalDate)
import System.Environment (getEnv)
import Test.Hspec

spec :: Spec
spec =
    beforeAll setup $ do
        describe "Get Movie" $ do
            it "Parses the movie response" $ \api -> do
                api.getMovie 25930 >>= \case
                    Nothing -> expectationFailure "Parsing failed"
                    Just movie -> do
                        movie.title `shouldBe` "Madonna: Drowned World Tour 2001"
                        movie.tagline `shouldBe` Just "Music makes the people come together."
                        movie.releaseDate `shouldBe` Just (fromOrdinalDate 2001 238)
        describe "Get Movie" $ do
            it "Sets the description to null when empty string" $ \api -> do
                api.getMovie 68575 >>= \case
                    Nothing -> expectationFailure "Parsing failed"
                    Just movie -> do
                        movie.title `shouldBe` "Superbus - Live à Paris"
                        movie.tagline `shouldBe` Nothing
                        movie.overview `shouldBe` Nothing
        describe "Search Package" $ do
            itShouldMatchMovieId "Exact Match" "Madonna" "Drowned World Tour 2001" 25930
            itShouldMatchMovieId "Exact Match" "Underworld" "Everything Everything" 19420
            itShouldMatchMovieId "Exact Match" "Cher" "Live in Concert" 76865
            itShouldMatchMovieId "Missing Year Suffix" "Madonna" "Drowned World Tour" 25930
            itShouldMatchMovieId "Extra Year Suffix" "Cher" "Live in Concert (1999)" 76865
            itShouldMatchMovieId "Extra Artist Name" "Daft Punk" "Interstella 5555: The 5tory of the 5ecret 5tar 5ystem" 11049
            itShouldMatchMovieId "Extra Artist Name, Shortened Movie Name" "Daft Punk" "Interstella 5555" 11049
            itShouldMatchMovieId "Missing Live Keyword and Year" "Moby" "Hotel Tour" 45687
        -- TODO:
        -- itShouldMatchMovieId "International title" "Madonna" "In Bed With Madonna" 10174
        describe "Normalise Package Title" $ do
            it "Removes year with brackets" $ \_ -> Tmdb.normaliseMovieTitle "Live (1999)" `shouldBe` "Live"
  where
    itShouldMatchMovieId :: (HasCallStack) => T.Text -> T.Text -> T.Text -> Tmdb.Id -> SpecWith Api
    itShouldMatchMovieId testName artistName packageName expectedId = do
        it (T.unpack $ testName <> " (" <> artistName <> " - " <> packageName <> ")") $
            searchedMovieIdShouldBe artistName packageName expectedId
    searchedMovieIdShouldBe :: (HasCallStack) => T.Text -> T.Text -> Tmdb.Id -> Tmdb.Api -> IO ()
    searchedMovieIdShouldBe artistName packageName expectedId api = do
        movies <- uncurry api.searchMovie $ Tmdb.prepareSearchTokens artistName packageName
        (Tmdb.filterSearchResults artistName packageName movies <&> (.id)) `shouldBe` Just expectedId

    setup = do
        apiKey <- getEnv "TMDB_API_KEY"
        let logger lvl msg pairs = when (lvl == LogAttention) $ do
                print msg
                print pairs
        return $ Tmdb.api apiKey logger
