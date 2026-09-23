module Conflix.Scanner.Endpoints (Endpoints, endpoints) where

import Conflix.Common.BuildInfo
import Conflix.Common.OpenApi
import Conflix.Common.Server
import Conflix.Scanner.App
import Conflix.Scanner.Job
import Conflix.Scanner.Resources.Api.IO (apiIO)
import Conflix.Scanner.Resources.Ffmpeg.IO
import Conflix.Scanner.Resources.FileSystem.IO
import Conflix.Scanner.Resources.JobRunner.IO
import Conflix.Scanner.Resources.Logger.IO
import Conflix.Scanner.RootVideoDir (RootVideoDir (toFilePath))
import Conflix.Scanner.Tasks.Clean
import Conflix.Scanner.Tasks.Scan
import Control.Monad.IO.Class
import Control.Monad.Reader
import Data.Aeson
import Data.Functor
import Data.OpenApi.Schema (ToSchema)
import qualified Data.Text as T
import GHC.Generics (Generic)
import Servant hiding (Endpoints)

type Endpoints =
    OpenApiTag "Index"
        :> Summary "Index endpoint. Provides build number"
        :> Get '[JSON] IndexResponse
        :<|> TasksEndpoints

endpoints :: ServerT Endpoints AppM
endpoints = index :<|> tasksEndpoints

index :: AppM IndexResponse
index = IndexResponse "Welcome to Conflix's Scanner" <$> liftIO buildTagOrCommit

type TasksEndpoints =
    ( OpenApiTag "Tasks"
        :> "tasks"
        :> ( Summary "Get Task Queue" :> Get '[JSON] TasksQueueResponse
                :<|> Summary "Add Scanning task to queue" :> "scan" :> PostAccepted '[JSON] NoContent
                :<|> Summary "Add Cleanning task to queue" :> "clean" :> PostAccepted '[JSON] NoContent
           )
    )

data TasksQueueResponse = TasksQueueResponse
    { current_task :: Maybe CurrentTaskResponse
    , pending_tasks :: [T.Text]
    }
    deriving stock (Generic)

instance ToJSON TasksQueueResponse
instance ToSchema TasksQueueResponse
data CurrentTaskResponse = CurrentTaskResponse
    { name :: T.Text
    , progress :: JobProgress
    }
    deriving stock (Generic)
instance ToJSON CurrentTaskResponse
instance ToSchema CurrentTaskResponse

tasksEndpoints :: ServerT TasksEndpoints AppM
tasksEndpoints = getQueueStatus :<|> doScan :<|> doClean
  where
    getQueueStatus = do
        st <- ask
        (current, pending) <-
            liftIO $
                liftA2
                    (,)
                    (getCurrentJob st.taskRunner)
                    (getQueue st.taskRunner)
        let currentResponse =
                current <&> \(task, progress) ->
                    CurrentTaskResponse task.name progress
        return $ TasksQueueResponse currentResponse ((.name) <$> pending)
    doScan = do
        st <- ask
        let ioLogger = loggerIO st.logger
        doTask $
            scanTask
                st.videoDir.toFilePath
                st.pathMatchers
                st.videoDir
                ioLogger
                fileSystemIO
                (apiIO ioLogger st.apiUrl)
                (ffmpegIO ioLogger)
                (jobRunnerIO st.videoProcessor)

    doClean = do
        st <- ask
        let ioLogger = loggerIO st.logger
        doTask $
            cleanTask
                st.videoDir
                (apiIO ioLogger st.apiUrl)
                fileSystemIO
                ioLogger
    doTask task = do
        st <- ask
        liftIO $ addJobToQueue st.taskRunner task
        return NoContent
