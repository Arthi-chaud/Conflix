{-# LANGUAGE OverloadedStrings #-}

module Endpoints.PackageSpec (spec) where

import Conflix.Api.Db.Models
import Data.Aeson
import qualified Data.ByteString.Char8 as BS
import qualified Data.Text as T
import Data.Time
import qualified Data.UUID as UUID
import Models
import Network.HTTP.Types
import Seed.Default
import SetupApp
import Test.Hspec
import Test.Hspec.Wai
import Utils

spec :: Spec
spec = withApp defaultRepo $ do
    describe "Get one" $ do
        it "With poster and banner" $ do
            package <- artist1Package1 <$> getState
            poster <- artist1Package1Poster <$> getState
            banner <- artist1Package1Banner <$> getState
            artist <- artist1 <$> getState
            res <- get ("/packages/" <> UUID.toASCIIBytes package.uuid <> "?with=poster,banner,artist")
            statusShouldBe200 res
            body <- decodeJSONResObject res
            body `shouldBePackageModel` package
            body .: "poster" `shouldParseSpec` \imageObj -> shouldBeImageModel imageObj poster
            body .: "banner" `shouldParseSpec` \imageObj -> shouldBeImageModel imageObj banner
            body .: "artist" `shouldParseSpec` \artistObj -> shouldBeArtistModel artistObj artist

        it "Without relations" $ do
            package <- artist1Package1 <$> getState
            res <- get ("/packages/" <> UUID.toASCIIBytes package.uuid)
            statusShouldBe200 res
            body <- decodeJSONResObject res
            body `shouldBePackageModel` package
            body `shouldNotHaveKey` "poster"
            body `shouldNotHaveKey` "banner"
            body `shouldNotHaveKey` "artist"

        it "Will null image" $ do
            package <- artist2Package1 <$> getState
            poster <- artist2Package1Poster <$> getState
            res <- get ("/packages/" <> UUID.toASCIIBytes package.uuid <> "?with=poster,banner")
            statusShouldBe200 res
            body <- decodeJSONResObject res
            body `shouldBePackageModel` package
            body `shouldNotHaveKey` "artist"
            body .: "poster" `shouldParseSpec` \imageObj -> shouldBeImageModel imageObj poster
            body .: "banner" `shouldParse` Null

        describe "Errors" $ do
            it "Nil UUID: should return 404" $ do
                get ("/packages/" <> UUID.toASCIIBytes UUID.nil) `shouldRespondWith` 404

    describe "Get many" $ do
        describe "Filter" $ do
            it "By Artist" $ do
                artist <- artist1 <$> getState
                expected <- artist1Package1 <$> getState
                res <- get $ "/packages?artist=" <> UUID.toASCIIBytes artist.uuid
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 1
                items !! 0 `shouldBePackageModel` expected

            it "By Name" $ do
                expected <- artist2Package1 <$> getState
                res <- get $ "/packages?name=" <> BS.pack (T.unpack expected.name)
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 1
                items !! 0 `shouldBePackageModel` expected
        describe "Pagination" $ do
            it "Take 1" $ do
                res <- get "/packages?sort_by=release_date&order=desc&take=1"
                expected <- artist1Package1 <$> getState
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 1
                items !! 0 `shouldBePackageModel` expected
            it "Skip 1" $ do
                res <- get "/packages?sort_by=release_date&order=desc&take=1&skip=1"
                expected <- artist2Package1 <$> getState
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 1
                items !! 0 `shouldBePackageModel` expected
        describe "Sort" $ do
            it "Name, desc" $ do
                res <- get "/packages?sort_by=name&order=asc"
                firstPackage <- artist2Package1 <$> getState
                secondPackage <- artist1Package1 <$> getState
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 2
                items !! 0 `shouldBePackageModel` firstPackage
                items !! 1 `shouldBePackageModel` secondPackage
            it "Release date, with includes" $ do
                res <- get "/packages?sort_by=release_date&with=artist,banner"
                firstPackage <- artist2Package1 <$> getState
                secondPackage <- artist1Package1 <$> getState
                statusShouldBe200 res
                items <- decodeJSONResArray res
                liftSpec $ length items `shouldBe` 2
                items !! 0 `shouldBePackageModel` firstPackage
                items !! 1 `shouldBePackageModel` secondPackage

    describe "Update Package" $ do
        let putPackageInfo uuid dto = request methodPut ("/packages/" <> UUID.toASCIIBytes uuid) [("Content-Type", "application/json")] (encode dto)
        it "Set Release Date" $ do
            let newReleaseDate = parseTimeOrError False defaultTimeLocale "%Y-%m-%d" "2026-10-02"
            package <- artist2Package1 <$> getState
            let expected = package{releaseDate = Just newReleaseDate}
            let dto = object ["release_date" .= newReleaseDate]
            res <- putPackageInfo package.uuid dto
            statusShouldBe200 res
            obj <- decodeJSONResObject res
            obj `shouldBePackageModel` expected
