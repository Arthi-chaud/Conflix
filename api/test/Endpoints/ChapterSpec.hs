{-# LANGUAGE OverloadedStrings #-}

module Endpoints.ChapterSpec (spec) where

import qualified Conflix.Api.Db.Models as Db
import Data.Aeson (Value (Null), (.:))
import qualified Data.UUID as UUID
import Models
import Seed.Default
import SetupApp
import Test.Hspec
import Test.Hspec.Wai
import Utils

spec :: Spec
spec = withApp defaultRepo $ do
    describe "Chapters" $ do
        describe "Get one" $ do
            it "With artist, movie and thumbnail" $ do
                movie <- artist1Movie1 <$> getState
                chapter <- artist1Movie1Chapter1 <$> getState
                thumbnail <- artist1Movie1Chapter1Thumbnail <$> getState
                artist <- artist1 <$> getState
                res <- get ("/chapters/" <> UUID.toASCIIBytes (Db.chapterId chapter) <> "?with=artist,movie,thumbnail")
                statusShouldBe200 res
                item <- decodeJSONResObject res
                item `shouldBeChapterModel` chapter
                item .: "artist" `shouldParseSpec` \artistObj -> shouldBeArtistModel artistObj artist
                item .: "movie" `shouldParseSpec` \movieObj -> shouldBeMovieModel movieObj movie
                item .: "thumbnail" `shouldParseSpec` \thumbnailObj -> shouldBeImageModel thumbnailObj thumbnail
            it "With null thumbnail" $ do
                chapter <- artist1Movie1Chapter2 <$> getState
                res <- get ("/chapters/" <> UUID.toASCIIBytes (Db.chapterId chapter) <> "?with=thumbnail")
                statusShouldBe200 res
                item <- decodeJSONResObject res
                item `shouldBeChapterModel` chapter
                item `shouldNotHaveKey` "artist"
                item `shouldNotHaveKey` "movie"
                item .: "thumbnail" `shouldParse` Null
            describe "Errors" $ do
                it "Nil UUID: should return 404" $ do
                    get ("/chapters/" <> UUID.toASCIIBytes UUID.nil) `shouldRespondWith` 404
        describe "Get many" $ do
            it "Filter by Artist, Sort By Start Time" $ do
                artist <- artist1 <$> getState
                expected1 <- artist1Movie1Chapter1 <$> getState
                expected2 <- artist1Movie1Chapter2 <$> getState
                res <- get $ "/chapters?sort_by=start_time&artist=" <> UUID.toASCIIBytes (Db.artistId artist)
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 2
                items !! 0 `shouldBeChapterModel` expected1
                items !! 1 `shouldBeChapterModel` expected2
            it "Take 1, Sort by Start Time" $ do
                res <- get "/chapters?sort_by=start_time&take=1"
                expected <- artist1Movie1Chapter1 <$> getState
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 1
                items !! 0 `shouldBeChapterModel` expected
            it "Skip 1, Sort by Start Time" $ do
                res <- get "/chapters?sort_by=start_time&take=1&skip=1"
                expected <- artist2Movie1Chapter1 <$> getState
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 1
                items !! 0 `shouldBeChapterModel` expected

            it "Take 1, Sort by name" $ do
                res <- get "/chapters?sort_by=name&order=asc&take=1"
                expected <- artist2Movie1Chapter1 <$> getState
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 1
                items !! 0 `shouldBeChapterModel` expected

        describe "Filter by movie" $ do
            it "First chapter" $ do
                movie <- artist1Movie1 <$> getState
                chapter <- artist1Movie1Chapter1 <$> getState
                res <- get ("/chapters?take=1&movie=" <> UUID.toASCIIBytes (Db.movieId movie))
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 1
                let item = items !! 0
                item `shouldBeChapterModel` chapter

            it "With null thumbnail" $ do
                movie <- artist1Movie1 <$> getState
                chapter <- artist1Movie1Chapter2 <$> getState
                res <- get ("/chapters?skip=1&take=1&movie=" <> UUID.toASCIIBytes (Db.movieId movie))
                items <- decodeJSONResArray res
                statusShouldBe200 res
                liftSpec $ length items `shouldBe` 1
                let item = items !! 0
                item `shouldBeChapterModel` chapter
