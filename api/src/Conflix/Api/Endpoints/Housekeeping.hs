module Conflix.Api.Endpoints.Housekeeping (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Housekeeping (runHousekeeping)
import Conflix.Common.OpenApi
import Servant

type API =
    OpenApiTag "Housekeeping"
        :> "housekeeping"
        :> Summary "Run housekeeping tasks"
        :> PostNoContent

endpoints :: ServerT API AppM
endpoints = NoContent <$ runHousekeeping
