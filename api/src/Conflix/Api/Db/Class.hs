{-# LANGUAGE UndecidableInstances #-}

module Conflix.Api.Db.Class (
    MonadDb (..),
    MonadLockDb (..),
    runStatement,
    DbError (..),
) where

import Control.Exception
import Control.Monad.IO.Class
import Hasql.Pool
import Hasql.Statement (Statement)
import Hasql.Transaction (statement)
import Hasql.Transaction.Sessions

class (MonadIO m) => MonadDb m where
    withDb :: Statement () a -> m a

runStatement :: Pool -> Statement () a -> IO (Either UsageError a)
runStatement dbPool stmt = use dbPool $ transaction Serializable Write $ statement () stmt

class MonadLockDb m where
    withLockedDb :: m a -> m a

newtype DbError = MkDbError String deriving (Show)

instance Exception DbError
