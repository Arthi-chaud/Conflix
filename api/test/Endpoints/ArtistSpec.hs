{-# LANGUAGE OverloadedStrings #-}

module Endpoints.ArtistSpec (spec) where

import qualified Conflix.Api.Db.Models as Db
import Data.Aeson ((.:))
import qualified Data.UUID as UUID
import Seed.Default
import Seed.Repo
import SetupApp
import Test.Hspec
import Test.Hspec.Wai
import Utils

spec :: Spec
spec = withApp defaultRepo $ do
    describe "Get Artist" $ do
        it "Bad UUID: should return 400" $ do
            get "/artists/AAA" `shouldRespondWith` 400
        it "Nil UUID: should return the correct object" $ do
            get ("/artists/" <> UUID.toASCIIBytes UUID.nil) `shouldRespondWith` 404
        it "Valid UUID: should return the correct object" $ do
            artistId <- Db.artistId . head . _artists . _repo <$> getState
            res <- get ("/artists/" <> UUID.toASCIIBytes artistId)
            statusShouldBe200 res
            jsonBody <- decodeJSONResponse res
            jsonBody .: "id" `shouldParse` artistId
