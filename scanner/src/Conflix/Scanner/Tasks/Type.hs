module Conflix.Scanner.Tasks.Type (
    -- * Task
    Task,
    mkTask,
) where

import Conflix.Scanner.Job
import qualified Data.Text as T

type Task = Job

-- | Alias to 'Job''s constructor
mkTask :: T.Text -> (((JobProgress -> JobProgress) -> m ()) -> m ()) -> Job m
mkTask = Job
