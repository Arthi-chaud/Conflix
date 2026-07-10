module Conflix.Api.Endpoints.Housekeeping (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Housekeeping (runHousekeeping)
import Servant
import Conflix.Common.Swagger

type API =
    SwaggerTag "Housekeeping"
        :> "housekeeping"
        :> Summary "Run housekeeping tasks"
        :> Post '[JSON] ()

endpoints :: ServerT API AppM
endpoints = runHousekeeping
