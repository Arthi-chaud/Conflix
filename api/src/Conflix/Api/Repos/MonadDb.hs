{-# LANGUAGE UndecidableInstances #-}

module Conflix.Api.Repos.MonadDb (MonadDb (..)) where

import Control.Monad.IO.Class
import Control.Monad.Reader
import Hasql.Pool
import Hasql.Statement
import Hasql.Transaction
import Hasql.Transaction.Sessions

class (MonadIO m) => MonadDb m where
    withDb :: Statement () a -> m a

instance (MonadIO m, MonadReader Pool m) => MonadDb m where
    withDb stmt = do
        dbPool <- ask
        res <- liftIO $ use dbPool $ transaction Serializable Write $ statement () stmt
        case res of
            Right val -> pure val
            Left err -> liftIO $ fail (show err)
