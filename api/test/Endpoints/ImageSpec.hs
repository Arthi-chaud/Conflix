{-# LANGUAGE OverloadedStrings #-}

module Endpoints.ImageSpec (spec) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Image
import Data.Aeson ((.:))
import qualified Data.UUID as UUID
import Seed.Default
import SetupApp
import Test.Hspec
import Test.Hspec.Wai
import Utils

spec :: Spec
spec = withApp defaultRepo $ do
    describe "Image" $ do
        it "should return image info" $ do
            image <- artist1Image <$> getState
            res <- get ("/images/" <> UUID.toASCIIBytes (Db.imageId image))
            statusShouldBe200 res
            body <- decodeJSONResObject res
            body .: "id" `shouldParse` Db.imageId image
            body .: "colors" `shouldParse` (fmap (show . toImageColor) <$> Db.imageColors image)
            body .: "blurhash" `shouldParse` Db.imageBlurhash image
            body .: "aspect_ratio" `shouldParse` Db.imageAspectRatio image

        describe "Errors" $ do
            it "should return 404" $ do
                get ("/images/" <> UUID.toASCIIBytes UUID.nil) `shouldRespondWith` 404
