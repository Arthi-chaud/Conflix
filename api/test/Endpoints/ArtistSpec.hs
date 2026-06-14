{-# LANGUAGE OverloadedStrings #-}

module Endpoints.ArtistSpec (spec) where

import qualified Conflix.Api.Db.Models as Db
import Control.Monad.Reader
import Data.Aeson (Object, eitherDecode, (.:))
import Data.Aeson.Types (Result (Success), parse)
import Data.ByteString.Lazy (ByteString)
import qualified Data.UUID as UUID
import Network.HTTP.Types.Status
import Network.Wai.Test
import Seed.Default
import Seed.Repo
import SetupApp
import Test.Hspec
import Test.Hspec.Wai

decodeJSON :: (MonadFail m) => ByteString -> m Object
decodeJSON = either fail return . eitherDecode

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
            liftIO $ simpleStatus res `shouldBe` ok200
            jsonBody <- decodeJSON $ simpleBody res
            liftIO (parse (.: "id") jsonBody `shouldBe` Success artistId)
