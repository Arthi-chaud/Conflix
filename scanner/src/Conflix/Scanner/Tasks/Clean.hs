module Conflix.Scanner.Tasks.Clean (cleanTask) where

import Conflix.Scanner.Tasks.Type

cleanTask :: (Applicative m) => Task m
cleanTask = Task "Clean" (\_ -> pure ())
