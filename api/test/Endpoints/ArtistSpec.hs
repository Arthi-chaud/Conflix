{-# LANGUAGE OverloadedStrings #-}

module Endpoints.ArtistSpec (spec) where

import qualified Conflix.Api.Db.Models as Db
import Data.Aeson ((.:))
import qualified Data.UUID as UUID
import Seed.Default
import SetupApp
import Test.Hspec
import Test.Hspec.Wai
import Utils

spec :: Spec
spec = withApp defaultRepo $ do
    describe "Get Artist" $ do
        describe "Errors" $ do
            it "Bad UUID: should return 400" $ do
                get "/artists/AAA" `shouldRespondWith` 400
            it "Nil UUID: should return 404" $ do
                get ("/artists/" <> UUID.toASCIIBytes UUID.nil) `shouldRespondWith` 404
        it "should return artist with image" $ do
            artist <- artist1 <$> getState
            image <- artist1Image <$> getState
            res <- get ("/artists/" <> UUID.toASCIIBytes (Db.artistId artist))
            statusShouldBe200 res
            body <- decodeJSONResponse res
            body .: "id" `shouldParse` Db.artistId artist
            body .: "name" `shouldParse` Db.artistName artist
            body .: "registered_at" `shouldParse` Db.artistRegisteredAt artist
            (body .: "image") `shouldParseSpec` \imageObj -> do
                imageObj .: "id" `shouldParse` Db.imageId image
