{-# LANGUAGE OverloadedStrings #-}

module Endpoints.FileSpec (spec) where

import Conflix.Api.Db.Models
import Conflix.Api.Models.File (UpdateFile (UpdateFile))
import Data.Aeson (encode)
import qualified Data.UUID as UUID
import Models
import Network.HTTP.Types
import qualified Rel8
import Seed.Default
import SetupApp
import Test.Hspec
import Test.Hspec.Wai
import Utils

spec :: Spec
spec = withApp defaultRepo $ do
    describe "Get file" $ do
        it "Should return file info" $ do
            file <- file1 <$> getState
            res <- get ("/files/" <> UUID.toASCIIBytes file.uuid)
            statusShouldBe200 res
            decodeJSONResObject res >>= (`shouldBeFileModel` file)

        describe "Errors" $ do
            it "Should return 404" $ do
                get ("/files/" <> UUID.toASCIIBytes UUID.nil) `shouldRespondWith` 404

    describe "Update file" $ do
        let putFileInfo uuid dto = request methodPut ("/files/" <> UUID.toASCIIBytes uuid) [("Content-Type", "application/json")] (encode dto)
        it "Should update file info" $ do
            file <- file1 <$> getState
            let expected = file{quality = Just $ Rel8.Enum P240, duration = Just 10}
            let dto = UpdateFile (Just P240) (Just 10)
            res <- putFileInfo file.uuid dto
            statusShouldBe200 res
            obj <- decodeJSONResObject res
            obj `shouldBeFileModel` expected

        describe "Errors" $ do
            it "Should return 404" $ do
                let dto = UpdateFile (Just P240) (Just 10)
                putFileInfo UUID.nil dto `shouldRespondWith` 404
