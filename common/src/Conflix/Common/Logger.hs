{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RankNTypes #-}

module Conflix.Common.Logger (
    -- * Type
    Logger,
    LogLevel (..),

    -- * Setup
    withStdoutLogger,
    readEnvMinLogLevel,

    -- * Class
    MonadLog (..),
    logTrace,
    logInfo,
    logAttention,
    --- * Without extra data
    logMessage_,
    logTrace_,
    logInfo_,
    logAttention_,

    -- * Helpers
    (.=),
    Pair,
) where

import Control.Monad.IO.Class
import Data.Aeson
import Data.Aeson.KeyMap
import Data.Aeson.Text (encodeToLazyText)
import Data.Aeson.Types
import qualified Data.Map as Map
import Data.Text as T
import qualified Data.Text.IO as Text
import Data.Text.Lazy as T (toStrict)
import Data.Time
import Log (LogLevel (..), LogMessage (..))
import qualified Log
import qualified Log.Internal.Logger as Log
import System.Environment.Blank
import System.IO (stderr)
import Text.Printf

type Logger = LogLevel -> T.Text -> [Pair] -> IO ()

class MonadLog m where
    logMessage :: LogLevel -> T.Text -> [Pair] -> m ()

logMessage_ :: (MonadLog m) => LogLevel -> Text -> m ()
logMessage_ lvl txt = logMessage lvl txt []

logTrace, logInfo, logAttention :: (MonadLog m) => Text -> [Pair] -> m ()
logTrace = logMessage LogTrace
logInfo = logMessage LogInfo
logAttention = logMessage LogAttention

logTrace_, logInfo_, logAttention_ :: (MonadLog m) => Text -> m ()
logTrace_ = logMessage_ LogTrace
logInfo_ = logMessage_ LogInfo
logAttention_ = logMessage_ LogAttention

-- | Reads the env var "LOG_LEVEL" (value between 0 and 2 inc.) and returns a 'LogLevel'
--
-- LOG_LEVEL=0 will return 'LogTrace'
readEnvMinLogLevel :: IO LogLevel
readEnvMinLogLevel = do
    logLevelS <- getEnv "LOG_LEVEL"
    case logLevelS of
        Just "" -> return Log.defaultLogLevel
        Just "0" -> return LogTrace
        Just "1" -> return LogInfo
        Just "2" -> return LogAttention
        Just _ -> printf "Invalid log level. Using %s instead" (Prelude.show Log.defaultLogLevel) >> return Log.defaultLogLevel
        Nothing -> return Log.defaultLogLevel

withStdoutLogger :: Text -> LogLevel -> (Logger -> IO ()) -> IO ()
withStdoutLogger appName minLogLevel action = do
    logger <- Log.mkLogger appName (Text.hPutStrLn stderr . formatLogMessage)
    Log.withLogger
        logger
        ( \lgr ->
            let runLog = Log.runLogT appName lgr minLogLevel
             in runLog $ do
                    runLog $ Log.logTrace_ "Logger created"
                    liftIO $
                        action
                            ( \lvl msg extraData ->
                                runLog $ Log.logMessage lvl msg (object extraData)
                            )
                    runLog $ Log.logTrace_ "Logger destroyed"
        )

formatLogMessage :: LogMessage -> Text
formatLogMessage LogMessage{..} =
    T.concat $
        [ T.pack $ formatTime defaultTimeLocale "[%Y-%m-%d %H:%M:%S]" lmTime
        , " "
        , T.concat ["[", lmComponent, "]"]
        , " "
        , T.concat ["[", Log.showLogLevel lmLevel, "]"]
        , " "
        , lmMessage
        ]
            ++ if lmData == emptyObject
                then []
                else [" ", fmtData lmData]
  where
    fmtData (Object kvs) = Map.foldMapWithKey (\key val -> T.concat [key, "=", T.toStrict $ encodeToLazyText val, " "]) $ toMapText kvs
    fmtData val = T.toStrict $ encodeToLazyText val
