module Conflix.Scanner.Resources.JobRunner.Type (JobRunner (..), jobRunnerNoop) where

import qualified Conflix.Scanner.Job as Job

newtype JobRunner jobM m = JobRunner {addToQueue :: Job.Job jobM -> m ()}

jobRunnerNoop :: (Applicative m) => JobRunner jobM m
jobRunnerNoop = JobRunner $ const (pure ())
