{-# LANGUAGE OverloadedStrings #-}

module Endpoints.ArtistSpec (spec) where

import Conflix.Api.Db.Models
import Data.Aeson (Value (Null), (.:))
import qualified Data.ByteString.Char8 as BS
import qualified Data.Text as T
import qualified Data.UUID as UUID
import Lens.Micro
import Models
import Seed.Default
import Seed.Repo
import SetupApp
import Test.Hspec
import Test.Hspec.Wai
import Utils

spec :: Spec
spec = withApp defaultRepo $ do
    describe "Get one" $ do
        it "Should return artist with image" $ do
            artist <- artist1 <$> getState
            image <- artist1Image <$> getState
            res <- get ("/artists/" <> UUID.toASCIIBytes artist.uuid <> "?with=image")
            statusShouldBe200 res
            body <- decodeJSONResObject res
            body `shouldBeArtistModel` artist
            body .: "image" `shouldParseSpec` \imageObj -> shouldBeImageModel imageObj image

        it "Should return artist without image" $ do
            artist <- artist1 <$> getState
            res <- get ("/artists/" <> UUID.toASCIIBytes artist.uuid)
            statusShouldBe200 res
            body <- decodeJSONResObject res
            body `shouldBeArtistModel` artist
            body `shouldNotHaveKey` "image"

        it "Should return artist will null image" $ do
            artist <- artist2 <$> getState
            res <- get ("/artists/" <> UUID.toASCIIBytes artist.uuid <> "?with=image")
            statusShouldBe200 res
            body <- decodeJSONResObject res
            body `shouldBeArtistModel` artist
            body `shouldHaveKey` "image"
            body .: "image" `shouldParse` Null

        describe "Errors" $ do
            it "Bad UUID: should return 400" $ do
                get "/artists/AAA" `shouldRespondWith` 400
            it "Nil UUID: should return 404" $ do
                get ("/artists/" <> UUID.toASCIIBytes UUID.nil) `shouldRespondWith` 404

    describe "Get many" $ do
        it "Should return all artists" $ do
            res <- get "/artists"
            allArtists <- (^. artists) . toRepo <$> getState
            statusShouldBe200 res
            items <- decodeJSONResArray res
            liftSpec $ length items `shouldBe` length allArtists
            items !! 0 `shouldBeArtistModel` (allArtists !! 0)
            items !! 1 `shouldBeArtistModel` (allArtists !! 1)
        describe "Pagination" $ do
            it "take 1" $ do
                res <- get "/artists?take=1"
                expected <- artist1 <$> getState
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 1
                items !! 0 `shouldBeArtistModel` expected
            it "skip 1" $ do
                res <- get "/artists?take=1&skip=1"
                expected <- artist2 <$> getState
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 1
                items !! 0 `shouldBeArtistModel` expected
        describe "Sort" $ do
            it "name, desc" $ do
                res <- get "/artists?sort_by=name&order=desc"
                firstArtist <- artist2 <$> getState
                secondArtist <- artist1 <$> getState
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 2
                items !! 0 `shouldBeArtistModel` firstArtist
                items !! 1 `shouldBeArtistModel` secondArtist

        describe "Filter" $ do
            it "Artist Name" $ do
                artist <- artist2 <$> getState
                res <- get ("/artists?name=" <> BS.pack (T.unpack artist.name))
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 1
                items !! 0 `shouldBeArtistModel` artist
