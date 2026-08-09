module Conflix.Scanner.Resources.JobProgress.IO (jobProgressIO) where

import qualified Conflix.Scanner.Job as Job
import Conflix.Scanner.Resources.JobProgress.Type

jobProgressIO :: ((Job.JobProgress -> Job.JobProgress) -> IO ()) -> JobProgress IO
jobProgressIO = JobProgress
