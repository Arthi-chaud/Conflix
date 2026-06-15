{-# LANGUAGE OverloadedStrings #-}

module Endpoints.FileSpec (spec) where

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
    describe "File" $ do
        it "Should return file info" $ do
            file <- file1 <$> getState
            res <- get ("/files/" <> UUID.toASCIIBytes (Db.fileId file))
            statusShouldBe200 res
            decodeJSONResObject res >>= (`shouldBeFileModel` file)

        describe "Errors" $ do
            it "Should return 404" $ do
                get ("/files/" <> UUID.toASCIIBytes UUID.nil) `shouldRespondWith` 404
