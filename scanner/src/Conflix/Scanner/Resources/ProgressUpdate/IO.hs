module Conflix.Scanner.Resources.ProgressUpdate.IO (progressUpdateIO) where

import Conflix.Scanner.Resources.ProgressUpdate.Type
import Conflix.Scanner.Tasks.Progress

progressUpdateIO :: ((TaskProgress -> TaskProgress) -> IO ()) -> ProgressUpdate IO
progressUpdateIO = ProgressUpdate
