module Conflix.Api.Db.Lock (MonadLockDb (..), DbLock, newDbLock, closeDbLock, openDbLock) where

import Control.Concurrent
import Control.Monad.IO.Class

class MonadLockDb m where
    withLockedDb :: m a -> m a

newtype DbLock = MkDbLock (MVar ())

newDbLock :: IO DbLock
newDbLock = MkDbLock <$> newEmptyMVar

closeDbLock :: (MonadIO m) => DbLock -> m ()
closeDbLock (MkDbLock mvar) = liftIO $ putMVar mvar ()

openDbLock :: (MonadIO m) => DbLock -> m ()
openDbLock (MkDbLock mvar) = liftIO $ takeMVar mvar
