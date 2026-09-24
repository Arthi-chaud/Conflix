{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Setup (
    withDbPool,
    createDbPool,
    closeDbPool,
    applyMigrations,
) where

import Conflix.Common.Env (getEnvNotNull)
import Conflix.Common.Logger
import Control.Exception
import Control.Monad
import qualified Data.Text as T
import qualified Hasql.Connection.Setting as Hasql
import qualified Hasql.Connection.Setting.Connection as Hasql
import qualified Hasql.Connection.Setting.Connection.Param as Hasql
import Hasql.Migration
import Hasql.Pool as HasqlPool
import Hasql.Pool.Config as HasqlPool
import Hasql.Transaction.Sessions

createDbPool :: IO Pool
createDbPool = do
    setting <- readEnvDbSettings
    HasqlPool.acquire $ HasqlPool.settings [HasqlPool.staticConnectionSettings [setting]]

closeDbPool :: Pool -> IO ()
closeDbPool = release

withDbPool :: Logger -> (Pool -> IO ()) -> IO ()
withDbPool logMsg action = do
    pool <- createDbPool
    logMsg LogTrace "Database pool acquired" []
    action pool `finally` do
        closeDbPool pool
        logMsg LogTrace "Database pool released" []

applyMigrations :: Logger -> Pool -> IO ()
applyMigrations logMsg pool = do
    migrations <- loadMigrationsFromDirectory "./migrations"
    r <-
        use
            pool
            $ transaction ReadCommitted Write
            $ forM (MigrationInitialization : migrations) runMigration

    case r of
        Left e -> logMsg LogAttention (T.pack $ show e) [] >> fail "Running migrations failed"
        _ -> logMsg LogInfo "Migrations run successfully" []

readEnvDbSettings :: IO Hasql.Setting
readEnvDbSettings = do
    Hasql.connection
        . Hasql.params
        <$> sequence
            [ Hasql.host <$> getEnvText "POSTGRES_HOST"
            , Hasql.user <$> getEnvText "POSTGRES_USER"
            , Hasql.password <$> getEnvText "POSTGRES_PASSWORD"
            , Hasql.dbname <$> getEnvText "POSTGRES_DB"
            , pure $ Hasql.port 5432
            ]
  where
    getEnvText s = T.pack <$> getEnvNotNull s
