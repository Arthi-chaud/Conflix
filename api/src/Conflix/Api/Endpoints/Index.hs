{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Endpoints.Index (API, endpoints) where

import Conflix.Api.App
import Conflix.Common.BuildInfo
import Conflix.Common.OpenApi
import Conflix.Common.Server (IndexResponse (..))
import Control.Monad.IO.Class
import Servant

type API = OpenApiTag "Index" :> Summary "Index endpoint. Provides build number" :> Get '[JSON] IndexResponse

endpoints :: ServerT API AppM
endpoints = IndexResponse "Welcome to Conflix's API" <$> liftIO buildTagOrCommit
