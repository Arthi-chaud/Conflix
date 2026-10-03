{-# LANGUAGE OverloadedStrings #-}

module Endpoints.PackageMetadataSpec (spec) where

import Conflix.Api.Db.Models (Package (..))
import Conflix.Api.Models.Package (PackageMetadataDto (..))
import Data.Aeson
import qualified Data.UUID as UUID
import Network.HTTP.Types
import Seed.Default
import SetupApp
import Test.Hspec
import Test.Hspec.Wai
import Utils

spec :: Spec
spec = withApp defaultRepo $ do
    describe "Post metadata" $ do
        it "Should set metadata" $ do
            package <- artist1Package1 <$> getState
            postMetadata package.uuid testDto `shouldRespondWith` 201

            res <- get ("/packages/" <> UUID.toASCIIBytes package.uuid <> "?with=metadata")
            statusShouldBe200 res
            body <- decodeJSONResObject res
            body .: "metadata" `shouldParseSpec` \obj -> do
                obj .: "tagline" `shouldParse` ("Tagline" :: String)
                obj .: "description" `shouldParse` ("Desc" :: String)
                obj .: "tmdb_id" `shouldParse` (1 :: Int)
                obj .: "rating" `shouldParse` (Nothing :: Maybe Int)

        it "Should overwrite metadata" $ do
            package <- artist1Package1 <$> getState
            postMetadata
                package.uuid
                testDto{tagline = Nothing, description = Just "A"}
                `shouldRespondWith` 201

            res <- get ("/packages/" <> UUID.toASCIIBytes package.uuid <> "?with=metadata")
            statusShouldBe200 res
            body <- decodeJSONResObject res
            body .: "metadata" `shouldParseSpec` \obj -> do
                obj .: "tagline" `shouldParse` (Nothing :: Maybe Int)
                obj .: "description" `shouldParse` ("A" :: String)
                obj .: "tmdb_id" `shouldParse` (1 :: Int)

        describe "Errors" $ do
            it "Nil UUID: should return 404" $ do
                postMetadata UUID.nil testDto `shouldRespondWith` 404
  where
    testDto = PackageMetadataDto{description = Just "Desc", tmdbId = Just 1, tagline = Just "Tagline", rating = Nothing}
    postMetadata packageId dto =
        request methodPost ("/packages/" <> UUID.toASCIIBytes packageId <> "/metadata") [("Content-Type", "application/json")] $
            encode $
                object
                    [ "description" .= dto.description
                    , "tagline" .= dto.tagline
                    , "tmdb_id" .= dto.tmdbId
                    , "rating" .= dto.rating
                    ]
