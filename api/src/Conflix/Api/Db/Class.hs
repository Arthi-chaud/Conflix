{-# LANGUAGE UndecidableInstances #-}

module Conflix.Api.Db.Class (
    MonadDb (..),
    runStatement,
    DbError (..),
) where

import Control.Exception
import Control.Monad.Except
import Control.Monad.IO.Class
import Hasql.Pool
import Hasql.Statement (Statement)
import Hasql.Transaction (statement)
import Hasql.Transaction.Sessions

class (MonadIO m) => MonadDb m where
    withDb :: Statement () a -> m a

instance (MonadDb m) => MonadDb (ExceptT e m) where
    withDb stmt = ExceptT (Right <$> withDb stmt)

runStatement :: Pool -> Statement () a -> IO (Either UsageError a)
runStatement dbPool stmt = use dbPool $ transaction Serializable Write $ statement () stmt

newtype DbError = MkDbError String deriving stock (Show)

instance Exception DbError
