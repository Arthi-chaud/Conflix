{-# LANGUAGE OverloadedStrings #-}

module Endpoints.MovieSpec (spec) where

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
    describe "Movie" $ do
        describe "Get one" $ do
            it "With artist and package" $ do
                movie <- artist1Movie1 <$> getState
                package <- artist1Package1 <$> getState
                artist <- artist1 <$> getState
                res <- get ("/movies/" <> UUID.toASCIIBytes (Db.movieId movie) <> "?with=artist,package,thumbnail")
                statusShouldBe200 res
                body <- decodeJSONResObject res
                body `shouldBeMovieModel` movie
                body .: "artist" `shouldParseSpec` \artistObj -> shouldBeArtistModel artistObj artist
                body .: "package" `shouldParseSpec` \packageObj -> shouldBePackageModel packageObj package
                body .: "thumbnail" `shouldParse` Null

            it "Without relations" $ do
                movie <- artist2Movie1 <$> getState
                res <- get ("/movies/" <> UUID.toASCIIBytes (Db.movieId movie))
                statusShouldBe200 res
                body <- decodeJSONResObject res
                body `shouldBeMovieModel` movie
                body `shouldNotHaveKey` "thumbnail"
                body `shouldNotHaveKey` "package"
                body `shouldNotHaveKey` "artist"

        describe "Errors" $ do
            it "Nil UUID: should return 404" $ do
                get ("/packages/" <> UUID.toASCIIBytes UUID.nil) `shouldRespondWith` 404

        describe "Get many" $ do
            describe "Filter" $ do
                it "By Artist" $ do
                    artist <- artist1 <$> getState
                    expected <- artist1Movie1 <$> getState
                    res <- get $ "/movies?artist=" <> UUID.toASCIIBytes (Db.artistId artist)
                    statusShouldBe200 res
                    items <- decodeJSONResArray res
                    liftSpec $ length items `shouldBe` 1
                    items !! 0 `shouldBeMovieModel` expected
        describe "Pagination" $ do
            it "Take 1" $ do
                res <- get "/movies?sort_by=add_date&take=1"
                expected <- artist1Movie1 <$> getState
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 1
                items !! 0 `shouldBeMovieModel` expected
            it "Skip 1" $ do
                res <- get "/movies?sort_by=add_date&take=1&skip=1"
                expected <- artist2Movie1 <$> getState
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 1
                items !! 0 `shouldBeMovieModel` expected

        describe "Sort" $ do
            it "Name, desc" $ do
                res <- get "/movies?sort_by=name&order=asc"
                firstMovie <- artist2Movie1 <$> getState
                secondMovie <- artist1Movie1 <$> getState
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 2
                items !! 0 `shouldBeMovieModel` firstMovie
                items !! 1 `shouldBeMovieModel` secondMovie
