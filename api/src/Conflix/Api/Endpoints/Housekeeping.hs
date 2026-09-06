module Conflix.Api.Endpoints.Housekeeping (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Housekeeping (runHousekeeping)
import Conflix.Common.Swagger
import Servant

type API =
    SwaggerTag "Housekeeping"
        :> "housekeeping"
        :> Summary "Run housekeeping tasks"
        :> PostNoContent

endpoints :: ServerT API AppM
endpoints = NoContent <$ runHousekeeping
