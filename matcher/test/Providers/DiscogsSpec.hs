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
