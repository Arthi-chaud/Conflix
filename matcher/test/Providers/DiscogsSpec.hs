module Providers.DiscogsSpec (spec) where

import Conflix.Common.Logger
import qualified Conflix.Matcher.Providers.Discogs as Discogs
import Conflix.Matcher.Providers.Discogs.Models
import Control.Monad
import Data.Functor
import qualified Data.Text as T
import System.Environment (getEnv)
import Test.Hspec

spec :: Spec
spec =
    beforeAll setup $ do
        describe "Get Artist" $ do
            it "Easy" $ searchedArtistIdShouldBe "Madonna" 8760
            it "Different casing" $ searchedArtistIdShouldBe "TheAudience" 195558
            it "Special Character (!)" $ searchedArtistIdShouldBe "P!nk" 36988
            it "Use '&' instead of 'and'" $ searchedArtistIdShouldBe "Christine and The Queens" 2714640
            it "Use '+' instead of 'and'" $ searchedArtistIdShouldBe "Florence + The Machine" 994835
        -- TODO:
        -- it "Handle extra leading 'the'" $ searchedArtistIdShouldBe "The Black Eyed Peas" 79759
        describe "Pick Image" $ do
            it "Picks image with closest aspect ratio" $ \api -> do
                martist <- api.getArtist 9663
                let image = martist >>= Discogs.getArtistImage
                (image <&> (.url)) `shouldBe` Just "https://i.discogs.com/iJc3mhMAz_8A25I-mrwjolWVQ9-iu1jl3wFG_7dqNE4/rs:fit/g:sm/q:90/h:263/w:180/czM6Ly9kaXNjb2dz/LWRhdGFiYXNlLWlt/YWdlcy9BLTk2NjMt/MTEyNzc2MzIwOC5q/cGVn.jpeg"
        describe "Get Artist Description" $ do
            it "Gets plaintext description" $ \api -> do
                martist <- api.getArtist 116118
                case martist >>= Discogs.artistDescription <&> T.unpack of
                    Nothing -> expectationFailure "Description is null"
                    Just description -> do
                        description `shouldStartWith` "British singer born on"
                        description `shouldContain` "Wales.\nHer"
                        description `shouldEndWith` "pop group 3SL."
  where
    searchedArtistIdShouldBe :: (HasCallStack) => T.Text -> Int -> Discogs.Api -> IO ()
    searchedArtistIdShouldBe name expectedId api = do
        artists <- api.searchArtist name
        (Discogs.filterSearchResults name artists <&> (.id)) `shouldBe` Just expectedId

    setup = do
        apiKey <- getEnv "DISCOGS_API_KEY"
        let logger lvl msg pairs = when (lvl == LogAttention) $ do
                print msg
                print pairs
        return $ Discogs.api apiKey logger
