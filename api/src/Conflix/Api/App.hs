{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE NamedFieldPuns #-}
{-# LANGUAGE RankNTypes #-}

module Conflix.Api.App (AppM, State (..)) where

import Conflix.Common.Logger
import Control.Monad.IO.Class
import Control.Monad.Trans.Reader
import Hasql.Pool (Pool)
import Servant

data State = MkState
    { logger :: forall a. LogT IO a -> IO a
    , dbPool :: Pool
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
