module Conflix.Scanner.Thumbnail.Type (ThumbnailJobRunner, ThumbnailJobRunnerResource) where

import qualified Conflix.Scanner.Job as Job
import qualified Conflix.Scanner.Resources.JobRunner.Type as Resource

type ThumbnailJobRunnerResource m = Resource.JobRunner IO m
type ThumbnailJobRunner = Job.JobRunner
