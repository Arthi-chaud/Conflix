{-# LANGUAGE OverloadedStrings #-}

module Endpoints.ImageSpec (spec) where

import qualified Conflix.Api.Db.Models as Db
import qualified Data.UUID as UUID
import Models
import Seed.Default
import SetupApp
import Test.Hspec
import Test.Hspec.Wai
import Utils

spec :: Spec
spec = withApp defaultRepo $ do
    describe "Image" $ do
        it "Should return image info" $ do
            image <- artist1Image <$> getState
            res <- get ("/images/" <> UUID.toASCIIBytes (Db.imageId image))
            statusShouldBe200 res
            decodeJSONResObject res >>= (`shouldBeImageModel` image)

        describe "Errors" $ do
            it "Should return 404" $ do
                get ("/images/" <> UUID.toASCIIBytes UUID.nil) `shouldRespondWith` 404
