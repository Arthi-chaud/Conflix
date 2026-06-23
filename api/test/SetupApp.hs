{-# LANGUAGE OverloadedStrings #-}

module SetupApp (withApp) where

import Conflix.Api.App
import Conflix.Api.Db.Setup
import qualified Conflix.Api.Endpoints as Endpoints
import Conflix.Api.ImageProcessor (killImageProcessor, newImageProcessor)
import Conflix.Common.Logger (LogLevel (LogAttention), RunLogger)
import Control.Monad.Reader
import Data.IORef (newIORef, readIORef, writeIORef)
import Log.Logger
import Log.Monad (runLogT)
import Seed.Db
import Servant
import Test.Hspec

withApp :: Seed a -> SpecWith (a, Application) -> Spec
withApp seed tests = do
    stateRef <- runIO $ newIORef Nothing
    beforeAll
        ( do
            logger' <- mkLogger "" (const $ pure ())
            let runLog :: RunLogger a
                runLog = runLogT "" logger' LogAttention
            pool <- createDbPool
            applyMigrations runLog pool
            repo <- seedDb pool seed
            imgProc <- newImageProcessor pool (const $ pure ())
            writeIORef stateRef (Just (pool, logger', imgProc))
            let api = Proxy :: Proxy Endpoints.Endpoints
                st = MkState runLog pool imgProc
            return (repo, serve api $ hoistServer api (`runReaderT` st) Endpoints.endpoints)
        )
        $ afterAll_
            ( readIORef stateRef >>= \case
                Nothing -> pure ()
                Just (pool, logger, imgProc) -> do
                    killImageProcessor imgProc
                    wipeDb pool
                    closeDbPool pool
                    shutdownLogger logger
            )
            tests
