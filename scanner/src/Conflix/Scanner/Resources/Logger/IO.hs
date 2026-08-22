module Conflix.Scanner.Resources.Logger.IO (loggerIO) where

import Conflix.Common.Logger as Common
import Conflix.Scanner.Resources.Logger.Type as Resource

loggerIO :: Common.Logger -> Resource.Logger IO
loggerIO = Logger
