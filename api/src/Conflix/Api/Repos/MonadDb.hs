{-# LANGUAGE UndecidableInstances #-}

module Conflix.Api.Repos.MonadDb (MonadDb (..), MonadLockDb (..)) where

import Control.Monad.Except (ExceptT (ExceptT))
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

instance {-# OVERLAPPING #-} (MonadDb m) => MonadDb (ExceptT e m) where
    withDb stmt = ExceptT (Right <$> withDb stmt)

class MonadLockDb m where
    withLockedDb :: m a -> m a
