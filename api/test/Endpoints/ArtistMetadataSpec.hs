{-# LANGUAGE OverloadedStrings #-}

module Endpoints.ArtistMetadataSpec (spec) where

import Conflix.Api.Db.Models (Artist (..))
import Conflix.Api.Models.Artist (ArtistMetadataDto (..))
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
            artist <- artist1 <$> getState
            postMetadata artist.uuid testDto `shouldRespondWith` 201

            res <- get ("/artists/" <> UUID.toASCIIBytes artist.uuid <> "?with=metadata")
            statusShouldBe200 res
            body <- decodeJSONResObject res
            body .: "metadata" `shouldParseSpec` \obj -> do
                obj .: "description" `shouldParse` testDto.description
                obj .: "discogs_id" `shouldParse` testDto.discogsId

        it "Should overwrite metadata" $ do
            artist <- artist1 <$> getState
            postMetadata
                artist.uuid
                testDto{discogsId = Nothing, description = Just "A"}
                `shouldRespondWith` 201

            res <- get ("/artists/" <> UUID.toASCIIBytes artist.uuid <> "?with=metadata")
            statusShouldBe200 res
            body <- decodeJSONResObject res
            body .: "metadata" `shouldParseSpec` \obj -> do
                obj .: "description" `shouldParse` ("A" :: String)
                obj .: "discogs_id" `shouldParse` (Nothing :: Maybe Int)

        describe "Errors" $ do
            it "Nil UUID: should return 404" $ do
                postMetadata UUID.nil testDto `shouldRespondWith` 404
  where
    testDto = ArtistMetadataDto{description = Just "Test", discogsId = Just 1234}
    postMetadata artistId dto =
        request methodPost ("/artists/" <> UUID.toASCIIBytes artistId <> "/metadata") [("Content-Type", "application/json")] $
            encode $
                object
                    [ "description" .= dto.description
                    , "discogs_id" .= dto.discogsId
                    ]
