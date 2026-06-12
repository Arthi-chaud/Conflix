{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RankNTypes #-}

module Conflix.Common.Logger (
    RunLogger,
    withStdoutLogger,
    readEnvMinLogLevel,
    LogLevel (..),
    MonadLog (..),
    LogT,

    -- * Logging functions
    logTrace,
    logTrace_,
    logAttention,
    logAttention_,
    logInfo,
    logInfo_,

    -- * Helpers
    (.=),
    object,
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
import Log
import Log.Internal.Logger
import System.Environment.Blank
import Text.Printf

type RunLogger a = LogT IO a -> IO a

-- | Reads the env var "LOG_LEVEL" (value between 0 and 2 inc.) and returns a 'LogLevel'
--
-- LOG_LEVEL=0 will return 'LogTrace'
readEnvMinLogLevel :: IO LogLevel
readEnvMinLogLevel = do
    logLevelS <- getEnv "LOG_LEVEL"
    case logLevelS of
        Just "0" -> return LogTrace
        Just "1" -> return LogInfo
        Just "2" -> return LogAttention
        Just _ -> printf "Invalid log level. Using %s instead" (Prelude.show defaultLogLevel) >> return defaultLogLevel
        Nothing -> return defaultLogLevel

withStdoutLogger :: Text -> LogLevel -> ((forall a. RunLogger a) -> IO ()) -> IO ()
withStdoutLogger appName minLogLevel action = do
    logger <- mkLogger appName (Text.putStrLn . formatLogMessage)
    withLogger
        logger
        ( \lgr ->
            let runLog = runLogT appName lgr minLogLevel
             in runLog $ do
                    runLog $ logTrace_ "Logger created"
                    liftIO $ action runLog
                    runLog $ logTrace_ "Logger destroyed"
        )

formatLogMessage :: LogMessage -> Text
formatLogMessage LogMessage{..} =
    T.concat $
        [ T.pack $ formatTime defaultTimeLocale "[%Y-%m-%d %H:%M:%S]" lmTime
        , " "
        , T.concat ["[", lmComponent, "]"]
        , " "
        , T.concat ["[", showLogLevel lmLevel, "]"]
        , " "
        , lmMessage
        ]
            ++ if lmData == emptyObject
                then []
                else [" ", fmtData lmData]
  where
    fmtData (Object kvs) = Map.foldMapWithKey (\key val -> T.concat [key, "=", T.toStrict $ encodeToLazyText val, " "]) $ toMapText kvs
    fmtData val = T.toStrict $ encodeToLazyText val
