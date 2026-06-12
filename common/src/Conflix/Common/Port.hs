module Conflix.Common.Port (readEnvPort) where

import Data.Ix
import System.Environment.Blank
import Text.Read

-- | Reads and validate the "PORT" environment variable. In case of failure, return the value passed as argumnet
readEnvPort :: Int -> IO Int
readEnvPort fallbackPort = do
    sPort <- getEnv "PORT"
    case readMaybe =<< sPort of
        Nothing -> pure fallbackPort
        Just port -> pure $ if inRange (0, 65535) port then port else fallbackPort
