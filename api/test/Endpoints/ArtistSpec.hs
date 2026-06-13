{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# LANGUAGE TypeFamilies #-}

module Endpoints.ArtistSpec (spec) where

import Conflix.Api.App
import Conflix.Api.Db.Setup
import qualified Conflix.Api.Endpoints as Endpoints
import Conflix.Common.Logger (LogLevel (LogAttention), RunLogger)
import Control.Monad.Reader
import Data.IORef (newIORef, readIORef, writeIORef)
import Log.Logger
import Log.Monad (runLogT)
import Servant
import Test.Hspec
import Test.Hspec.Wai

withApp :: SpecWith ((), Application) -> Spec
withApp tests = do
    stateRef <- runIO $ newIORef Nothing
    beforeAll
        ( do
            logger' <- mkLogger "" (const $ pure ())
            let runLog :: RunLogger a
                runLog = runLogT "" logger' LogAttention
            pool <- createDbPool
            applyMigrations runLog pool
            writeIORef stateRef (Just (pool, logger'))
            let api = Proxy :: Proxy Endpoints.Endpoints
                st = MkState runLog pool
            return ((), serve api $ hoistServer api (`runReaderT` st) Endpoints.endpoints)
        )
        $ afterAll_
            ( readIORef stateRef >>= \case
                Nothing -> pure ()
                Just (pool, logger) -> do
                    closeDbPool pool
                    shutdownLogger logger
            )
            tests

spec :: Spec
spec = withApp $ do
    describe "Get Artist" $ do
        it "Bad UUID: should return 400" $ do
            get "/artists/AAA" `shouldRespondWith` 400
        it "Nil UUID: should return 404" $ do
            get "/artists/00000000-0000-0000-0000-000000000000" `shouldRespondWith` 404
