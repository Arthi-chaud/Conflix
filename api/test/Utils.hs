{-# OPTIONS_GHC -Wno-missing-export-lists #-}
{-# OPTIONS_GHC -Wno-redundant-constraints #-}

module Utils where

import Control.Monad.IO.Class
import Control.Monad.Reader (MonadReader (..))
import Data.Aeson
import Data.Aeson.KeyMap
import qualified Data.Aeson.KeyMap as Aeson
import Data.Aeson.Types
import Data.ByteString.Lazy
import Network.HTTP.Types (Status, badRequest400, conflict409, created201, noContent204, notFound404, ok200)
import Network.Wai.Test (SResponse (simpleBody, simpleStatus))
import Test.Hspec
import Test.Hspec.Wai (WaiExpectation)
import Test.Hspec.Wai.Internal (WaiSession (..))

liftSpec :: (HasCallStack) => Expectation -> WaiExpectation s
liftSpec = liftIO

decodeJSON :: (HasCallStack, FromJSON a) => ByteString -> WaiSession s a
decodeJSON = either fail return . eitherDecode

decodeJSONResObject :: (HasCallStack) => SResponse -> WaiSession s Object
decodeJSONResObject = decodeJSON . simpleBody

decodeJSONResArray :: (HasCallStack, FromJSON a) => SResponse -> WaiSession s [a]
decodeJSONResArray = decodeJSON . simpleBody

shouldParse :: (HasCallStack, Eq a, Show a) => Parser a -> a -> WaiExpectation s
shouldParse parser expected = shouldParseSpec parser (liftSpec . (`shouldBe` expected))

parse_ :: (HasCallStack, Eq a, Show a) => Parser a -> WaiSession s a
parse_ parser = case parse (const parser) () of
    Error err -> fail err
    Success a -> pure a

shouldParseSpec :: (HasCallStack) => Parser a -> (a -> WaiExpectation s) -> WaiExpectation s
shouldParseSpec parser spec = case parse (const parser) () of
    Error err -> liftSpec $ expectationFailure err
    Success a -> spec a

shouldNotHaveKey :: (HasCallStack) => Object -> Key -> WaiExpectation s
shouldNotHaveKey obj k = liftSpec $ Aeson.lookup k obj `shouldBe` Nothing

shouldHaveKey :: (HasCallStack) => Object -> Key -> WaiExpectation s
shouldHaveKey obj k = liftSpec $ member k obj `shouldBe` True

statusShouldBe200 :: (HasCallStack) => SResponse -> WaiExpectation s
statusShouldBe200 res = statusShouldBe res ok200

statusShouldBe204 :: (HasCallStack) => SResponse -> WaiExpectation s
statusShouldBe204 res = statusShouldBe res noContent204

statusShouldBe201 :: (HasCallStack) => SResponse -> WaiExpectation s
statusShouldBe201 res = statusShouldBe res created201

statusShouldBe400 :: (HasCallStack) => SResponse -> WaiExpectation s
statusShouldBe400 res = statusShouldBe res badRequest400

statusShouldBe404 :: (HasCallStack) => SResponse -> WaiExpectation s
statusShouldBe404 res = statusShouldBe res notFound404

statusShouldBe409 :: (HasCallStack) => SResponse -> WaiExpectation s
statusShouldBe409 res = statusShouldBe res conflict409

statusShouldBe :: (HasCallStack) => SResponse -> Status -> WaiExpectation s
statusShouldBe res status = liftSpec $ simpleStatus res `shouldBe` status

instance MonadReader st (WaiSession st) where
    ask = WaiSession ask
    local f (WaiSession action) = WaiSession $ local f action
