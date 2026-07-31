module Conflix.Scanner.Tasks.Scan (scanTask) where

import Conflix.Scanner.Tasks.Type

scanTask :: Task
scanTask = Task "Scan" (\_ -> pure ())
