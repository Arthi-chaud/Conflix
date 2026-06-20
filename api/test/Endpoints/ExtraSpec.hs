{-# LANGUAGE OverloadedStrings #-}

module Endpoints.ExtraSpec (spec) where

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
    describe "Extra" $ do
        describe "Get one" $ do
            it "With relations, but null thumbnail" $ do
                extra <- artist1Package1Extra <$> getState
                package <- artist1Package1 <$> getState
                artist <- artist1 <$> getState
                res <- get ("/extras/" <> UUID.toASCIIBytes (Db.extraId extra) <> "?with=artist,package,thumbnail")
                statusShouldBe200 res
                body <- decodeJSONResObject res
                body `shouldBeExtraModel` extra
                body .: "artist" `shouldParseSpec` \artistObj -> shouldBeArtistModel artistObj artist
                body .: "package" `shouldParseSpec` \packageObj -> shouldBePackageModel packageObj package
                body .: "thumbnail" `shouldParse` Null

            it "With thumbnail" $ do
                extra <- artist2Package1Extra <$> getState
                thumbnail <- artist2ExtraThumbnail <$> getState
                res <- get ("/extras/" <> UUID.toASCIIBytes (Db.extraId extra) <> "?with=thumbnail")
                statusShouldBe200 res
                body <- decodeJSONResObject res
                body `shouldBeExtraModel` extra
                body `shouldNotHaveKey` "package"
                body `shouldNotHaveKey` "artist"
                body .: "thumbnail" `shouldParseSpec` \thumbnailObj -> shouldBeImageModel thumbnailObj thumbnail

        describe "Errors" $ do
            it "Nil UUID: should return 404" $ do
                get ("/extras/" <> UUID.toASCIIBytes UUID.nil) `shouldRespondWith` 404

        describe "Get many" $ do
            describe "Filter" $ do
                it "By Artist" $ do
                    artist <- artist1 <$> getState
                    expected <- artist1Package1Extra <$> getState
                    res <- get $ "/extras?artist=" <> UUID.toASCIIBytes (Db.artistId artist)
                    statusShouldBe200 res
                    items <- decodeJSONResArray res
                    liftSpec $ length items `shouldBe` 1
                    items !! 0 `shouldBeExtraModel` expected

                it "By Package" $ do
                    package <- artist2Package1 <$> getState
                    expected <- artist2Package1Extra <$> getState
                    res <- get $ "/extras?package=" <> UUID.toASCIIBytes (Db.packageId package)
                    statusShouldBe200 res
                    items <- decodeJSONResArray res
                    liftSpec $ length items `shouldBe` 1
                    items !! 0 `shouldBeExtraModel` expected

                it "By Type" $ do
                    expected <- artist1Package1Extra <$> getState
                    res <- get "/extras?extra_type=interview"
                    statusShouldBe200 res
                    items <- decodeJSONResArray res
                    liftSpec $ length items `shouldBe` 1
                    items !! 0 `shouldBeExtraModel` expected

            describe "Pagination" $ do
                it "Take 1" $ do
                    res <- get "/extras?sort_by=add_date&take=1"
                    expected <- artist1Package1Extra <$> getState
                    statusShouldBe200 res
                    items <- decodeJSONResArray res
                    liftSpec $ length items `shouldBe` 1
                    items !! 0 `shouldBeExtraModel` expected
                it "Skip 1" $ do
                    res <- get "/extras?sort_by=add_date&take=1&skip=1"
                    expected <- artist2Package1Extra <$> getState
                    statusShouldBe200 res
                    items <- decodeJSONResArray res
                    liftSpec $ length items `shouldBe` 1
                    items !! 0 `shouldBeExtraModel` expected

            describe "Sort" $ do
                it "Name, desc" $ do
                    res <- get "/extras?sort_by=name&order=asc"
                    firstExtra <- artist2Package1Extra <$> getState
                    secondExtra <- artist1Package1Extra <$> getState
                    statusShouldBe200 res
                    items <- decodeJSONResArray res
                    liftSpec $ length items `shouldBe` 2
                    items !! 0 `shouldBeExtraModel` firstExtra
                    items !! 1 `shouldBeExtraModel` secondExtra
