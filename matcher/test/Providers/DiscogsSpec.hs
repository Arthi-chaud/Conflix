module Providers.DiscogsSpec (spec) where

import Conflix.Common.Logger
import qualified Conflix.Matcher.Providers.Discogs.Features as Discogs
import Conflix.Matcher.Providers.Discogs.Models
import Conflix.Matcher.Providers.Discogs.Settings
import Control.Monad
import Data.Functor
import qualified Data.Text as T
import System.Environment (getEnv)
import Test.Hspec

spec :: Spec
spec =
    beforeAll setup $ do
        describe "Get Artist" $ do
            it "Easy" $ artistIdShouldBe "Madonna" 8760
            it "Different casing" $ artistIdShouldBe "TheAudience" 195558
            it "Special Character (!)" $ artistIdShouldBe "P!nk" 36988
            it "Use '&' instead of 'and'" $ artistIdShouldBe "Christine and The Queens" 2714640
            it "Use '+' instead of 'and'" $ artistIdShouldBe "Florence + The Machine" 994835
        describe "Pick Image" $ do
            it "Picks image with closest aspect ratio" $ \(apiKey, logger) -> do
                martist <- Discogs.getArtistById apiKey logger 9663
                let image = martist >>= Discogs.pickArtistImage
                (image <&> (.url)) `shouldBe` Just "https://i.discogs.com/iJc3mhMAz_8A25I-mrwjolWVQ9-iu1jl3wFG_7dqNE4/rs:fit/g:sm/q:90/h:263/w:180/czM6Ly9kaXNjb2dz/LWRhdGFiYXNlLWlt/YWdlcy9BLTk2NjMt/MTEyNzc2MzIwOC5q/cGVn.jpeg"
        describe "Get Artist Description" $ do
            it "Gets plaintext description" $ \(apiKey, logger) -> do
                martist <- Discogs.getArtistById apiKey logger 116118
                case martist >>= Discogs.getArtistDescription <&> T.unpack of
                    Nothing -> expectationFailure "Description is null"
                    Just description -> do
                        description `shouldStartWith` "British singer born on"
                        description `shouldContain` "Wales.\nHer"
                        description `shouldEndWith` "pop group 3SL."
  where
    artistIdShouldBe :: (HasCallStack) => T.Text -> Int -> (DiscogsApiKey, Logger) -> IO ()
    artistIdShouldBe name expectedId (apiToken, logger) = do
        artist <- Discogs.getArtistByName apiToken logger name
        (artist <&> (.id)) `shouldBe` Just expectedId

    setup = do
        apiKey <- getEnv "DISCOGS_API_KEY"
        let logger lvl msg pairs = when (lvl == LogAttention) $ do
                print msg
                print pairs
        return (apiKey, logger)
