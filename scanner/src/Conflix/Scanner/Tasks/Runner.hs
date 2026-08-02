module Conflix.Scanner.Tasks.Runner (
    TaskRunner,
    newTaskRunner,
    destroyTaskRunner,
    withTaskRunner,
    addTaskToQueue,
    getCurrentTask,
    getQueue,
) where

import Conflix.Scanner.Resources.ProgressUpdate.Type
import Conflix.Scanner.Tasks.Progress
import Conflix.Scanner.Tasks.Type
import Control.Arrow
import Control.Concurrent
import Control.Exception
import Control.Monad
import Data.List (uncons)

data TaskRunner = TaskRunner
    { queueState :: MVar [Task IO]
    , queueChan :: Chan (Task IO)
    , currentTask :: MVar (Maybe (Task IO, TaskProgress))
    , runnerThreadId :: ThreadId
    }

newTaskRunner :: IO TaskRunner
newTaskRunner = do
    queueState <- newMVar []
    queueChan <- newChan
    currentTask <- newMVar Nothing
    let onFinish = modifyMVar_ queueState (pure . maybe [] snd . uncons)
    runnerThreadId <-
        forkIO $
            taskRunner
                queueChan
                currentTask
                onFinish
    return $ TaskRunner{..}

destroyTaskRunner :: TaskRunner -> IO ()
destroyTaskRunner tr = do
    modifyMVar_ tr.currentTask (const $ pure Nothing)
    killThread tr.runnerThreadId

withTaskRunner :: (TaskRunner -> IO ()) -> IO ()
withTaskRunner action = do
    tr <- newTaskRunner
    action tr `finally` destroyTaskRunner tr

-- | Only adds task to queue if not already in there, otherwise move task to the end
addTaskToQueue :: TaskRunner -> Task IO -> IO ()
addTaskToQueue tr task =
    modifyMVar_ tr.queueState $
        \pending -> do
            let otherPending = filter (\t -> t.name /= task.name) pending
            when (length otherPending /= length pending) $
                writeChan tr.queueChan task
            pure (otherPending ++ [task])

getCurrentTask :: TaskRunner -> IO (Maybe (Task IO, TaskProgress))
getCurrentTask tr = readMVar tr.currentTask

getQueue :: TaskRunner -> IO [Task IO]
getQueue tr = readMVar tr.queueState

taskRunner :: Chan (Task IO) -> MVar (Maybe (Task IO, TaskProgress)) -> IO () -> IO ()
taskRunner queue progressHandle after = do
    task <- readChan queue
    modifyMVar_ progressHandle (pure . const (Just (task, initTaskProgress)))
    task.run (ProgressUpdate $ \f -> modifyMVar_ progressHandle $ pure . fmap (second f)) `finally` do
        modifyMVar_ progressHandle (pure . const Nothing)
        after
    taskRunner queue progressHandle after
