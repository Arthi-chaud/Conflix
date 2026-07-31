module Conflix.Scanner.Endpoints (Endpoints, endpoints) where

import Conflix.Common.BuildInfo
import Conflix.Common.Server
import Conflix.Common.Swagger
import Conflix.Scanner.App
import Control.Monad.IO.Class
import Servant hiding (Endpoints)

type Endpoints =
    SwaggerTag "Index"
        :> Summary "Index endpoint. Provides build number"
        :> Get '[JSON] IndexResponse

endpoints :: ServerT Endpoints AppM
endpoints = index

index :: AppM IndexResponse
index = IndexResponse "Welcome to Conflix's Scanner" <$> liftIO buildTagOrCommit
