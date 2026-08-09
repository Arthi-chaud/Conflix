module Conflix.Scanner.Resources.JobProgress.Type (JobProgress (..), jobProgressNoop, Job.processedCount, Job.percent, Job.currentItemName) where

import qualified Conflix.Scanner.Job as Job

newtype JobProgress m = JobProgress {update :: (Job.JobProgress -> Job.JobProgress) -> m ()}

jobProgressNoop :: (Applicative m) => JobProgress m
jobProgressNoop = JobProgress $ const (pure ())
