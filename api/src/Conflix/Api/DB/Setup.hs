{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Setup (
    withDbPool,
    createDbPool,
    closeDbPool,
    applyMigrations,
) where

import Conflix.Common.Logger
import Control.Exception
import Control.Monad
import qualified Data.ByteString.Char8 as BS
import qualified Data.Text as T
import qualified Hasql.Connection as DBConn
import Hasql.Migration
import Hasql.Pool (Pool, acquire, release, use)
import Hasql.Pool.Config as Pool
import Hasql.Transaction.Sessions
import System.Environment (getEnv)

createDbPool :: IO Pool
createDbPool = acquire (Pool.settings [Pool.dynamicConnectionSettings readEnvDbSettings])

closeDbPool :: Pool -> IO ()
closeDbPool = release

withDbPool :: RunLogger () -> (Pool -> IO ()) -> IO ()
withDbPool runLog action = do
    pool <- createDbPool
    runLog $ logTrace_ "Database pool acquired"
    action pool `finally` do
        closeDbPool pool
        runLog $ logTrace_ "Database pool released"

applyMigrations :: RunLogger () -> Pool -> IO ()
applyMigrations runLog pool = do
    migrations <- loadMigrationsFromDirectory "./migrations"
    r <-
        use
            pool
            $ transaction ReadCommitted Write
            $ forM (MigrationInitialization : migrations) runMigration

    case r of
        Left e -> runLog (logAttention_ (T.pack $ show e)) >> fail "Running migrations failed"
        _ -> runLog $ logInfo_ "Migrations run successfully"

readEnvDbSettings :: IO DBConn.Settings
readEnvDbSettings = do
    hostname <- getEnvText "POSTGRES_HOST"
    user <- getEnvText "POSTGRES_USER"
    pw <- getEnvText "POSTGRES_PASSWORD"
    db <- getEnvText "POSTGRES_DB"
    return $ DBConn.settings hostname 5432 user pw db
  where
    getEnvText s = BS.pack <$> getEnv s
