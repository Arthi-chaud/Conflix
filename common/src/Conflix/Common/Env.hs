module Conflix.Common.Env (getEnvNotNull) where

import Control.Monad
import System.Environment
import Text.Printf

-- | Like 'getEnv', but with a guard to reject empty env variables
getEnvNotNull :: String -> IO String
getEnvNotNull varName = do
    var <- getEnv varName
    when (null var) $ fail $ printf "Env var '%s' is empty" var
    return var
