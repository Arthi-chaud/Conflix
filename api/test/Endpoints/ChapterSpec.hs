{-# LANGUAGE OverloadedStrings #-}

module Endpoints.ChapterSpec (spec) where

import Conflix.Api.Db.Models
import qualified Conflix.Api.Models.Chapter as DTO
import Data.Aeson (Value (Null), encode, object, (.:), (.=))
import qualified Data.UUID as UUID
import Models
import Network.HTTP.Types
import Seed.Default
import SetupApp
import Test.Hspec
import Test.Hspec.Wai
import Utils

spec :: Spec
spec = do
    withApp defaultRepo $ do
        let postChapter dto =
                request methodPost "/chapters" [("Content-Type", "application/json")] $
                    encode $
                        object
                            [ "start_time" .= dto.startTime
                            , "end_time" .= dto.endTime
                            , "movie_id" .= dto.movieId
                            , "name" .= dto.name
                            ]
        describe "Create" $ do
            it "Creates a new chapter" $ do
                movie <- artist1Movie1 <$> getState
                let dto = DTO.ChapterDTO "C" 10 11 movie.uuid
                res <- postChapter dto
                statusShouldBe201 res
            describe "Error" $ do
                it "Invalid movie uuid" $ do
                    let dto = DTO.ChapterDTO "C" 0 1 UUID.nil
                    postChapter dto `shouldRespondWith` 404
                it "Already existing times" $ do
                    movie <- artist1Movie1 <$> getState
                    ch <- artist1Movie1Chapter1 <$> getState
                    let dto = DTO.ChapterDTO "C" ch.startTime ch.endTime movie.uuid
                    res <- postChapter dto
                    statusShouldBe409 res
                it "Invalid times" $ do
                    movie <- artist1Movie1 <$> getState
                    let dto = DTO.ChapterDTO "C" 10 9 movie.uuid
                    res <- postChapter dto
                    statusShouldBe400 res

    withApp defaultRepo $ do
        describe "Get one" $ do
            it "With artist, movie and thumbnail" $ do
                movie <- artist1Movie1 <$> getState
                chapter <- artist1Movie1Chapter1 <$> getState
                thumbnail <- artist1Movie1Chapter1Thumbnail <$> getState
                artist <- artist1 <$> getState
                res <- get ("/chapters/" <> UUID.toASCIIBytes chapter.uuid <> "?with=artist,movie,thumbnail")
                statusShouldBe200 res
                item <- decodeJSONResObject res
                item `shouldBeChapterModel` chapter
                item .: "artist" `shouldParseSpec` \artistObj -> shouldBeArtistModel artistObj artist
                item .: "movie" `shouldParseSpec` \movieObj -> shouldBeMovieModel movieObj movie
                item .: "thumbnail" `shouldParseSpec` \thumbnailObj -> shouldBeImageModel thumbnailObj thumbnail
            it "With null thumbnail" $ do
                chapter <- artist1Movie1Chapter2 <$> getState
                res <- get ("/chapters/" <> UUID.toASCIIBytes chapter.uuid <> "?with=thumbnail")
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
                res <- get $ "/chapters?sort_by=start_time&artist=" <> UUID.toASCIIBytes artist.uuid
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
                    res <- get ("/chapters?take=1&movie=" <> UUID.toASCIIBytes movie.uuid)
                    statusShouldBe200 res
                    items <- decodeJSONResArray res
                    liftSpec $ length items `shouldBe` 1
                    let item = items !! 0
                    item `shouldBeChapterModel` chapter

                it "With null thumbnail" $ do
                    movie <- artist1Movie1 <$> getState
                    chapter <- artist1Movie1Chapter2 <$> getState
                    res <- get ("/chapters?skip=1&take=1&movie=" <> UUID.toASCIIBytes movie.uuid)
                    items <- decodeJSONResArray res
                    statusShouldBe200 res
                    liftSpec $ length items `shouldBe` 1
                    let item = items !! 0
                    item `shouldBeChapterModel` chapter
