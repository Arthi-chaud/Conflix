module Conflix.Scanner.Resources.JobRunner.IO (jobRunnerIO) where

import qualified Conflix.Scanner.Job as Job
import Conflix.Scanner.Resources.JobRunner.Type

jobRunnerIO :: Job.JobRunner -> JobRunner IO IO
jobRunnerIO runner = JobRunner $ Job.addJobToQueue runner
