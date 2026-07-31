module Conflix.Scanner.Tasks.Clean (cleanTask) where

import Conflix.Scanner.Tasks.Type

cleanTask :: Task
cleanTask = Task "Clean" (\_ -> pure ())
