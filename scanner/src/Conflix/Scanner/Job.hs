module Conflix.Scanner.Job (
    -- * Type
    Job (..),

    -- * Progress
    JobProgress (..),
    initJobProgress,
    --- * Lenses
    percent,
    currentItemName,
    processedCount,

    -- *  Runner
    JobRunner,
    newJobRunner,
    destroyJobRunner,
    withJobRunner,
    addJobToQueue,
    getCurrentJob,
    getQueue,
) where

import Control.Concurrent
import Control.Exception
import Control.Monad
import Data.Aeson as Aeson
import Data.Bifunctor
import Data.List (uncons)
import Data.Swagger as Swagger
import qualified Data.Text as T
import Data.Word
import GHC.Generics
import Lens.Micro.TH

data Job m = Job
    { name :: T.Text
    , run ::
        ((JobProgress -> JobProgress) -> m ()) ->
        m ()
    }

-- | Progress of a task
data JobProgress = JobProgress
    { _percent :: Maybe Word8
    -- ^ Percentage of progress of the task
    , _currentItemName :: Maybe T.Text
    -- ^ Name of the current item being processed
    , _processedCount :: Maybe Word32
    -- ^ Number of processed items so far
    }
    deriving (Generic)

instance ToJSON JobProgress where
    toEncoding =
        genericToEncoding
            defaultOptions
                { Aeson.fieldLabelModifier = camelTo2 '_' . drop 1
                }
instance ToSchema JobProgress where
    declareNamedSchema =
        genericDeclareNamedSchema
            defaultSchemaOptions
                { Swagger.fieldLabelModifier = camelTo2 '_' . drop 1
                }

initJobProgress :: JobProgress
initJobProgress = JobProgress Nothing Nothing Nothing

makeLenses ''JobProgress

data JobRunner = JobRunner
    { queueState :: MVar [Job IO]
    , queueChan :: Chan (Job IO)
    , currentJob :: MVar (Maybe (Job IO, JobProgress))
    , runnerThreadId :: ThreadId
    }

newJobRunner :: IO JobRunner
newJobRunner = do
    queueState <- newMVar []
    queueChan <- newChan
    currentJob <- newMVar Nothing
    let onFinish = modifyMVar_ queueState (pure . maybe [] snd . uncons)
    runnerThreadId <-
        forkIO $
            taskRunner
                queueChan
                currentJob
                onFinish
    return $ JobRunner{..}

destroyJobRunner :: JobRunner -> IO ()
destroyJobRunner tr = do
    modifyMVar_ tr.currentJob (const $ pure Nothing)
    killThread tr.runnerThreadId

withJobRunner :: (JobRunner -> IO ()) -> IO ()
withJobRunner action = do
    tr <- newJobRunner
    action tr `finally` destroyJobRunner tr

-- | Only adds task to queue if not already in there, otherwise move task to the end
addJobToQueue :: JobRunner -> Job IO -> IO ()
addJobToQueue tr task =
    modifyMVar_ tr.queueState $
        \pending -> do
            let otherPending = filter (\t -> t.name /= task.name) pending
            when (length otherPending /= length pending) $
                writeChan tr.queueChan task
            pure (otherPending ++ [task])

getCurrentJob :: JobRunner -> IO (Maybe (Job IO, JobProgress))
getCurrentJob tr = readMVar tr.currentJob

getQueue :: JobRunner -> IO [Job IO]
getQueue tr = readMVar tr.queueState

taskRunner :: Chan (Job IO) -> MVar (Maybe (Job IO, JobProgress)) -> IO () -> IO ()
taskRunner queue progressHandle after = do
    task <- readChan queue
    modifyMVar_ progressHandle (pure . const (Just (task, initJobProgress)))
    task.run (\f -> modifyMVar_ progressHandle $ pure . fmap (second f)) `finally` do
        modifyMVar_ progressHandle (pure . const Nothing)
        after
    taskRunner queue progressHandle after
