module Conflix.Scanner.Tasks.Type (
    -- * Task
    Task,
    mkTask,
    TaskRunner,
) where

import Conflix.Scanner.Job
import qualified Conflix.Scanner.Job as Job
import qualified Data.Text as T

type Task = Job

-- | Alias to 'Job''s constructor
mkTask :: T.Text -> (((JobProgress -> JobProgress) -> m ()) -> m ()) -> Task m
mkTask = Job

type TaskRunner = Job.JobRunner
