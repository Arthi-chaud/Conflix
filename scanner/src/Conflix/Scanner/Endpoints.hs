module Conflix.Scanner.Endpoints (Endpoints, endpoints) where

import Conflix.Common.BuildInfo
import Conflix.Common.Server
import Conflix.Common.Swagger
import Conflix.Scanner.App
import Conflix.Scanner.Resources.Api.Type
import Conflix.Scanner.Resources.FileSystem.IO
import Conflix.Scanner.Resources.Logger.IO
import Conflix.Scanner.Tasks.Clean
import Conflix.Scanner.Tasks.Progress
import Conflix.Scanner.Tasks.Runner
import Conflix.Scanner.Tasks.Scan
import Conflix.Scanner.Tasks.Type
import Control.Monad.IO.Class
import Control.Monad.Reader
import Data.Aeson
import Data.Functor
import Data.Swagger.Schema (ToSchema)
import qualified Data.Text as T
import GHC.Generics (Generic)
import Servant hiding (Endpoints)

type Endpoints =
    SwaggerTag "Index"
        :> Summary "Index endpoint. Provides build number"
        :> Get '[JSON] IndexResponse
        :<|> TasksEndpoints

endpoints :: ServerT Endpoints AppM
endpoints = index :<|> tasksEndpoints

index :: AppM IndexResponse
index = IndexResponse "Welcome to Conflix's Scanner" <$> liftIO buildTagOrCommit

type TasksEndpoints =
    ( SwaggerTag "Tasks"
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
    , progress :: TaskProgress
    }
    deriving stock (Generic)
instance ToJSON CurrentTaskResponse
instance ToSchema CurrentTaskResponse

tasksEndpoints :: ServerT TasksEndpoints AppM
tasksEndpoints = getQueueStatus :<|> doScan :<|> doTask cleanTask
  where
    getQueueStatus = do
        st <- ask
        (current, pending) <-
            liftIO $
                liftA2
                    (,)
                    (getCurrentTask st.taskRunner)
                    (getQueue st.taskRunner)
        let currentResponse =
                current <&> \(task, progress) ->
                    CurrentTaskResponse task.name progress
        return $ TasksQueueResponse currentResponse ((.name) <$> pending)
    doScan = do
        st <- ask
        doTask $ scanTask st.videoDir st.pathMatchers (loggerIO $ getLogger st) fileSystemIO apiNoop
    doTask task = do
        st <- ask
        liftIO $ addTaskToQueue st.taskRunner task
        return NoContent
