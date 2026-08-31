{-# LANGUAGE OverloadedStrings #-}

module Endpoints.FileSpec (spec) where

import Conflix.Api.Db.Models
import Conflix.Api.Models.File (UpdateFile (UpdateFile))
import Control.Monad
import Data.Aeson (encode)
import Data.Aeson.Types (Object)
import Data.Base64.Types
import qualified Data.Text as T
import Data.Text.Encoding (encodeUtf8)
import Data.Text.Encoding.Base64
import qualified Data.UUID as UUID
import Models
import Network.HTTP.Types
import qualified Rel8
import Seed.Default
import SetupApp
import System.FilePath
import Test.Hspec
import Test.Hspec.Wai
import Utils

spec :: Spec
spec = do
    withApp defaultRepo $ do
        describe "Delete one" $ do
            it "Should delete file " $ do
                file <- file1 <$> getState
                delete ("/files/" <> UUID.toASCIIBytes file.uuid) `shouldRespondWith` 200
                get ("/files/" <> UUID.toASCIIBytes file.uuid) `shouldRespondWith` 404

    withApp defaultRepo $ do
        describe "Get one" $ do
            it "Should return file info" $ do
                file <- file1 <$> getState
                res <- get ("/files/" <> UUID.toASCIIBytes file.uuid)
                statusShouldBe200 res
                decodeJSONResObject res >>= (`shouldBeFileModel` file)

            describe "Errors" $ do
                it "Should return 404" $ do
                    get ("/files/" <> UUID.toASCIIBytes UUID.nil) `shouldRespondWith` 404

        describe "Update" $ do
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

        describe "Filter Paths" $ do
            it "Should filter out known paths" $ do
                file <- file1 <$> getState
                let unknownPaths = ["/path", "/paths"]
                res <-
                    request
                        methodGet
                        "/files/filter-unknown"
                        [("Content-Type", "application/json")]
                        (encode $ file.path : unknownPaths)
                statusShouldBe200 res
                list <- decodeJSONResArray res
                liftSpec $ do
                    length list `shouldBe` length unknownPaths
                    forM_ unknownPaths $ \unknownPath ->
                        (unknownPath `elem` list) `shouldBe` True

        describe "Get many" $ do
            describe "Filter by path" $ do
                let testCases =
                        [ ("exact path", id, 1)
                        , ("parent dir", takeDirectory, 2)
                        , ("parent dir x2", takeDirectory . takeDirectory, 2)
                        , ("other dir", const "/dir", 0)
                        ]
                forM_ testCases $ \(testName, f, expectedReturnedCount) ->
                    it ("should return file (" <> testName <> ")") $ do
                        file <- file1 <$> getState
                        res <- get ("/files?directory=" <> encodeUtf8 (extractBase64 $ encodeBase64 $ T.pack $ f $ T.unpack file.path))
                        statusShouldBe200 res
                        items <- decodeJSONResArray @Object res
                        liftSpec $ length items `shouldBe` expectedReturnedCount
