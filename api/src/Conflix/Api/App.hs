{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE NamedFieldPuns #-}
{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.App (
    AppM,
    State (..),
    MonadLog (..),
    MonadDb (..),
) where

import Conflix.Api.Db.Class (MonadDb (..), runStatement)
import Conflix.Api.Db.Lock
import Conflix.Api.ImageProcessor
import Conflix.Common.Logger
import Conflix.Common.Server (Error (InternalError), mkError)
import Control.Exception.Base
import Control.Monad.Except (ExceptT (ExceptT))
import Control.Monad.IO.Class
import Control.Monad.Reader
import Hasql.Pool (Pool, UsageError (..))
import Servant

data State = MkState
    { logger :: forall a. LogT IO a -> IO a
    , dbPool :: Pool
    , imageProcessor :: ImageProcessorHandle
    , imageDir :: FilePath
    , dbLock :: DbLock
    }

type AppM = ReaderT State Handler

withLogger :: LogT IO a -> AppM a
withLogger action = do
    MkState{logger} <- ask
    liftIO $ logger action

instance MonadLog AppM where
    logMessage lvl t v = withLogger $ logMessage lvl t v
    getLoggerEnv = withLogger getLoggerEnv
    localData p = withReaderT (\st -> st{logger = logger st . localData p})
    localDomain p = withReaderT (\st -> st{logger = logger st . localDomain p})
    localMaxLogLevel p = withReaderT (\st -> st{logger = logger st . localMaxLogLevel p})

instance MonadDb AppM where
    withDb stmt = do
        MkState{dbPool} <- ask
        res <- liftIO $ runStatement dbPool stmt
        case res of
            Right output -> return output
            Left err -> do
                liftIO $ print err
                case err of
                    (SessionUsageError execErr) ->
                        logAttention "Error running SQL statement." $ object ["error" .= show execErr]
                    (ConnectionUsageError conErr) -> do
                        logAttention "Failed to connect to DB." $ object ["error" .= show conErr]
                    AcquisitionTimeoutUsageError -> do
                        logAttention_ "Timeout acquiring a DB connection."
                throwError $ mkError InternalError "Internal server error"

instance MonadLockDb AppM where
    withLockedDb action = do
        s@MkState{dbLock} <- ask
        res <-
            liftIO $
                bracket_
                    (closeDbLock dbLock)
                    (openDbLock dbLock)
                    (let MkHandler a = runReaderT action s in a)
        lift $ Handler $ ExceptT $ pure res
