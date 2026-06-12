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
import Data.List (singleton)
import qualified Data.Text as T
import qualified Hasql.Connection.Setting as DBConn
import qualified Hasql.Connection.Setting.Connection as DBConn
import qualified Hasql.Connection.Setting.Connection.Param as DBConn
import Hasql.Migration
import Hasql.Pool (Pool, acquire, release, use)
import Hasql.Pool.Config as Pool
import Hasql.Transaction.Sessions
import System.Environment (getEnv)

createDbPool :: IO Pool
createDbPool = acquire (Pool.settings [Pool.dynamicConnectionSettings (singleton <$> readEnvDbSettings)])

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

readEnvDbSettings :: IO DBConn.Setting
readEnvDbSettings = do
    hostname <- getEnvText "POSTGRES_HOST"
    user <- getEnvText "POSTGRES_USER"
    pw <- getEnvText "POSTGRES_PASSWORD"
    db <- getEnvText "POSTGRES_DB"
    return $
        DBConn.connection $
            DBConn.params
                [ DBConn.host hostname
                , DBConn.user user
                , DBConn.password pw
                , DBConn.dbname db
                ]
  where
    getEnvText s = T.pack <$> getEnv s
