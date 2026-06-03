{-# LANGUAGE RankNTypes #-}

module Conflix.Common.Logger (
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
) where

import Data.Text
import qualified Data.Text.IO as Text
import Log
import Log.Internal.Logger
import System.Environment.Blank
import Text.Printf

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

withStdoutLogger :: Text -> LogLevel -> ((forall a. LogT IO a -> IO a) -> LogT IO ()) -> IO ()
withStdoutLogger appName minLogLevel action = do
    logger <- mkLogger appName (Text.putStrLn . showLogMessage Nothing)
    withLogger logger (\lgr -> let runLog = runLogT appName lgr minLogLevel in runLog $ action runLog)

-- TODO: Customise format
-- TODO: Color?
