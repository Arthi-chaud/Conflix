module Conflix.Scanner.Resources.Logger.Type (Logger (..), loggerNoop, LogLevel (..), (.=)) where

import Conflix.Common.Logger
import Data.Aeson.Types (Pair)
import Data.Text (Text)

newtype Logger m = Logger {logMessage :: LogLevel -> Text -> [Pair] -> m ()}

loggerNoop :: (Applicative m) => Logger m
loggerNoop = Logger $ \_ _ _ -> pure ()
