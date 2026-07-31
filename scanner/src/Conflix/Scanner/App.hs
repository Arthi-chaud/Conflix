module Conflix.Scanner.App (State (..)) where

import Conflix.Common.Logger
import Conflix.Scanner.Path.GlobMatcher
import Conflix.Scanner.Path.PathSpec.Compiled
import Conflix.Scanner.Tasks.Runner

data State = MkState
    { logger :: forall a. LogT IO a -> IO a
    , globs :: [GlobMatcher]
    , pathSpecs :: [CompiledPathSpec]
    , taskRunner :: TaskRunner
    }
