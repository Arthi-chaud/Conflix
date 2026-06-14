{-# OPTIONS_GHC -Wno-missing-export-lists #-}

module Utils where

import Control.Monad.IO.Class
import Data.Aeson
import Data.Aeson.Types
import Data.ByteString.Lazy
import Network.HTTP.Types (Status, badRequest400, notFound404, ok200)
import Network.Wai.Test (SResponse (simpleBody, simpleStatus))
import Test.Hspec
import Test.Hspec.Wai (WaiExpectation)

liftSpec :: Expectation -> WaiExpectation s
liftSpec = liftIO

decodeJSON :: (MonadFail m, FromJSON a) => ByteString -> m a
decodeJSON = either fail return . eitherDecode

decodeJSONResObject :: (MonadFail m) => SResponse -> m Object
decodeJSONResObject = decodeJSON . simpleBody

decodeJSONResArray :: (MonadFail m, FromJSON a) => SResponse -> m [a]
decodeJSONResArray = decodeJSON . simpleBody

shouldParse :: (Eq a, Show a) => Parser a -> a -> WaiExpectation s
shouldParse parser expected = shouldParseSpec parser (liftSpec . (`shouldBe` expected))

shouldParseSpec :: Parser a -> (a -> WaiExpectation s) -> WaiExpectation s
shouldParseSpec parser spec = case parse (const parser) () of
    Error err -> fail err
    Success a -> spec a

statusShouldBe200 :: SResponse -> WaiExpectation s
statusShouldBe200 res = statusShouldBe res ok200

statusShouldBe400 :: SResponse -> WaiExpectation s
statusShouldBe400 res = statusShouldBe res badRequest400

statusShouldBe404 :: SResponse -> WaiExpectation s
statusShouldBe404 res = statusShouldBe res notFound404

statusShouldBe :: SResponse -> Status -> WaiExpectation s
statusShouldBe res status = liftSpec $ simpleStatus res `shouldBe` status
