{-# LANGUAGE OverloadedStrings #-}

module Endpoints.ArtistSpec (spec) where

import qualified Conflix.Api.Db.Models as Db
import Data.Aeson (Value (Null), (.:))
import qualified Data.UUID as UUID
import Lens.Micro
import Seed.Default
import Seed.Repo
import SetupApp
import Test.Hspec
import Test.Hspec.Wai
import Utils

spec :: Spec
spec = withApp defaultRepo $ do
    describe "Artist" $ do
        describe "Get one" $ do
            it "should return artist with image" $ do
                artist <- artist1 <$> getState
                image <- artist1Image <$> getState
                res <- get ("/artists/" <> UUID.toASCIIBytes (Db.artistId artist))
                statusShouldBe200 res
                body <- decodeJSONResObject res
                body .: "id" `shouldParse` Db.artistId artist
                body .: "name" `shouldParse` Db.artistName artist
                body .: "registered_at" `shouldParse` Db.artistRegisteredAt artist
                body .: "image" `shouldParseSpec` \imageObj -> do
                    imageObj .: "id" `shouldParse` Db.imageId image

            it "should return artist without image" $ do
                artist <- artist2 <$> getState
                res <- get ("/artists/" <> UUID.toASCIIBytes (Db.artistId artist))
                statusShouldBe200 res
                body <- decodeJSONResObject res
                body .: "id" `shouldParse` Db.artistId artist
                body .: "name" `shouldParse` Db.artistName artist
                body .: "image" `shouldParse` Null

            describe "Errors" $ do
                it "Bad UUID: should return 400" $ do
                    get "/artists/AAA" `shouldRespondWith` 400
                it "Nil UUID: should return 404" $ do
                    get ("/artists/" <> UUID.toASCIIBytes UUID.nil) `shouldRespondWith` 404

        describe "Get many" $ do
            it "should return all artists" $ do
                res <- get "/artists"
                allArtists <- (^. artists) . toRepo <$> getState
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` length allArtists
                items !! 0 .: "name" `shouldParse` Db.artistName (allArtists !! 0)
                items !! 1 .: "name" `shouldParse` Db.artistName (allArtists !! 1)
            describe "Pagination" $ do
                it "take 1" $ do
                    res <- get "/artists?take=1"
                    expected <- artist1 <$> getState
                    statusShouldBe200 res
                    items <- decodeJSONResArray res
                    liftSpec $ length items `shouldBe` 1
                    items !! 0 .: "name" `shouldParse` Db.artistName expected
                it "skip 1" $ do
                    res <- get "/artists?take1&skip=1"
                    expected <- artist2 <$> getState
                    statusShouldBe200 res
                    items <- decodeJSONResArray res
                    liftSpec $ length items `shouldBe` 1
                    items !! 0 .: "name" `shouldParse` Db.artistName expected
            describe "Sort" $ do
                it "name, desc" $ do
                    res <- get "/artists?sortBy=name&order=desc"
                    firstArtist <- artist2 <$> getState
                    secondArtist <- artist1 <$> getState
                    statusShouldBe200 res
                    items <- decodeJSONResArray res
                    (items !! 0) .: "name" `shouldParse` Db.artistName firstArtist
                    (items !! 1) .: "name" `shouldParse` Db.artistName secondArtist
