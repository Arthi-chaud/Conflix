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

import Conflix.Common.Logger (LogLevel (LogInfo), MonadLog (logMessage), RunLogger)
import Control.Concurrent
import Control.Exception
import Control.Monad
import Data.Aeson as Aeson
import Data.Bifunctor
import Data.Functor
import Data.List (uncons)
import Data.Maybe (fromMaybe)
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

newJobRunner :: RunLogger () -> IO JobRunner
newJobRunner runLogger = do
    queueState <- newMVar []
    queueChan <- newChan
    currentJob <- newMVar Nothing
    let onFinish = modifyMVar_ queueState (pure . maybe [] snd . uncons)
    runnerThreadId <-
        forkIO $
            taskRunner
                queueChan
                currentJob
                runLogger
                onFinish
    return $ JobRunner{..}

destroyJobRunner :: JobRunner -> IO ()
destroyJobRunner tr = do
    modifyMVar_ tr.currentJob (const $ pure Nothing)
    killThread tr.runnerThreadId

withJobRunner :: RunLogger () -> (JobRunner -> IO ()) -> IO ()
withJobRunner runLogger action = do
    tr <- newJobRunner runLogger
    action tr `finally` destroyJobRunner tr

-- | Only adds task to queue if not already in there, otherwise move task to the end
addJobToQueue :: JobRunner -> Job IO -> IO ()
addJobToQueue tr task =
    modifyMVar_ tr.queueState $
        \pending -> do
            let otherPending = filter (\t -> t.name /= task.name) pending
            when (null pending || length otherPending /= length pending) $
                writeChan tr.queueChan task
            pure (otherPending ++ [task])

getCurrentJob :: JobRunner -> IO (Maybe (Job IO, JobProgress))
getCurrentJob tr = readMVar tr.currentJob

getQueue :: JobRunner -> IO [Job IO]
getQueue tr = readMVar tr.queueState

taskRunner :: Chan (Job IO) -> MVar (Maybe (Job IO, JobProgress)) -> RunLogger () -> IO () -> IO ()
taskRunner queue progressHandle runLogger after = do
    task <- readChan queue
    runLogger $ logMessage LogInfo "Running task" $ object ["name" .= task.name]
    modifyMVar_ progressHandle (pure . const (Just (task, initJobProgress)))
    task.run (\f -> modifyMVar_ progressHandle $ pure . fmap (second f)) `finally` do
        processedFileCount <-
            readMVar progressHandle <&> \case
                Nothing -> 0
                Just (_, progress) -> fromMaybe 0 progress._processedCount
        runLogger $
            logMessage LogInfo "Task ended" $
                object
                    ["name" .= task.name, "files processed" .= processedFileCount]
        modifyMVar_ progressHandle (pure . const Nothing)
        after
    taskRunner queue progressHandle runLogger after
