{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE NamedFieldPuns #-}

module Conflix.Api.App (
    AppM,
    State (..),
    MonadLog (..),
    MonadDb (..),
) where

import Conflix.Api.ImageProcessor
import Conflix.Common.Logger
import Control.Monad.IO.Class
import Control.Monad.Reader
import Hasql.Pool (Pool, use)
import Hasql.Statement
import Hasql.Transaction
import Hasql.Transaction.Sessions
import Servant

data State = MkState
    { logger :: forall a. LogT IO a -> IO a
    , dbPool :: Pool
    , imageProcessor :: ImageProcessor
    , imgDir :: FilePath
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

class (Monad m) => MonadDb m where
    withDb :: Statement () a -> m a

instance MonadDb AppM where
    withDb stmt = do
        MkState{dbPool} <- ask
        res <- liftIO $ use dbPool $ transaction Serializable Write $ statement () stmt
        case res of
            Right val -> pure val
            Left err -> fail (show err)
