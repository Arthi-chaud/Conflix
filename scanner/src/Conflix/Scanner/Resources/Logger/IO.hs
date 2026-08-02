module Conflix.Scanner.Resources.Logger.IO (loggerIO) where

import Conflix.Common.Logger
import Conflix.Scanner.Resources.Logger.Type (Logger (Logger))

loggerIO :: RunLogger () -> Logger IO
loggerIO runLogger = Logger $ \lvl msg obj -> runLogger $ logMessage lvl msg (object obj)
