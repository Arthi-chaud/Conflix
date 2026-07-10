{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Endpoints.Index (API, endpoints) where

import Conflix.Api.App
import Conflix.Common.BuildInfo
import Conflix.Common.Server (IndexResponse (..))
import Conflix.Common.Swagger
import Control.Monad.IO.Class
import Servant

type API = SwaggerTag "Index" :> Summary "Index endpoint. Provides build number" :> Get '[JSON] IndexResponse

endpoints :: ServerT API AppM
endpoints = IndexResponse "Welcome to Conflix's API" <$> liftIO buildTagOrCommit
