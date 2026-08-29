module Conflix.Scanner.VideoProcessor.Type (
    VideoProcessorJobRunner,
    VideoProcessorTask,
    VideoProcessorJobRunnerResource,
) where

import qualified Conflix.Scanner.Job as Job
import qualified Conflix.Scanner.Resources.JobRunner.Type as Resource

type VideoProcessorJobRunnerResource m = Resource.JobRunner m m
type VideoProcessorJobRunner = Job.JobRunner
type VideoProcessorTask = Job.Job
