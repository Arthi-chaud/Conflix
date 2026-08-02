module Conflix.Scanner.Resources.ProgressUpdate.Type (ProgressUpdate (..), progressUpdateNoop) where

import Conflix.Scanner.Tasks.Progress

newtype ProgressUpdate m = ProgressUpdate {update :: (TaskProgress -> TaskProgress) -> m ()}

progressUpdateNoop :: (Applicative m) => ProgressUpdate m
progressUpdateNoop = ProgressUpdate $ const (pure ())
