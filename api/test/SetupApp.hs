{-# LANGUAGE OverloadedStrings #-}

module SetupApp (withApp) where

import Conflix.Api.App
import Conflix.Api.Db.Lock
import Conflix.Api.Db.Setup
import qualified Conflix.Api.Endpoints as Endpoints
import Conflix.Api.ImageProcessor (killImageProcessor, newImageProcessor)
import Conflix.Common.Image
import Conflix.Common.Logger
import Conflix.Common.Mq
import Control.Monad.Reader
import Data.IORef (newIORef, readIORef, writeIORef)
import qualified Log
import Log.Logger (mkLogger, shutdownLogger)
import Log.Monad (runLogT)
import Seed.Db
import Servant
import System.Directory
import Test.Hspec

withApp :: Seed a -> SpecWith (a, Application) -> Spec
withApp seed tests = do
    stateRef <- runIO $ newIORef Nothing
    beforeAll
        ( do
            logger' <- mkLogger "" (const $ pure ())
            let runLog :: Logger
                runLog lvl txt data_ = runLogT "" logger' LogAttention (Log.logMessage lvl txt (Log.object data_))
            pool <- createDbPool
            applyMigrations runLog pool
            repo <- seedDb pool seed
            imgDir <- readEnvImgDir
            checkImgDir imgDir True
            dbLock <- newDbLock
            imgProc <- newImageProcessor runLog pool dbLock imgDir
            mq <- connectToMq
            writeIORef stateRef (Just (pool, logger', imgProc, imgDir, mq))
            let api = Proxy :: Proxy Endpoints.Endpoints
                st = MkState runLog pool imgProc imgDir dbLock mq
            return (repo, serve api $ hoistServer api (`runReaderT` st) Endpoints.endpoints)
        )
        $ afterAll_
            ( readIORef stateRef >>= \case
                Nothing -> pure ()
                Just (pool, logger, imgProc, imgDir, mq) -> do
                    killImageProcessor imgProc
                    removePathForcibly imgDir
                    wipeDb pool
                    closeDbPool pool
                    shutdownLogger logger
                    closeMqConnection mq
            )
            tests
