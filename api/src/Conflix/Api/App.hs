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
import Conflix.Api.Mq.Class (MonadMq, sendToMq)
import Conflix.Common.Logger
import qualified Conflix.Common.Mq as Mq
import Conflix.Common.Server (Error (InternalError), mkError)
import Control.Exception.Base
import Control.Monad.Except (ExceptT (ExceptT))
import Control.Monad.IO.Class
import Control.Monad.Reader
import Hasql.Pool (Pool, UsageError (..))
import Servant

data State = MkState
    { logger :: Logger
    , dbPool :: Pool
    , imageProcessor :: ImageProcessorHandle
    , imageDir :: FilePath
    , dbLock :: DbLock
    , mq :: Mq.MqHandle
    }

type AppM = ReaderT State Handler

instance MonadLog AppM where
    logMessage lvl t v = do
        MkState{logger} <- ask
        liftIO $ logger lvl t v

instance MonadMq AppM where
    sendToMq payload = do
        MkState{mq} <- ask
        liftIO $ Mq.sendToMq payload mq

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
                        logAttention "Error running SQL statement." ["error" .= show execErr]
                    (ConnectionUsageError conErr) -> do
                        logAttention "Failed to connect to DB." ["error" .= show conErr]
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
