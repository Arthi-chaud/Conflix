module Conflix.Api.Endpoints.Registration (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Models.Registration
import Conflix.Api.Registration (register)
import Conflix.Common.Server
import Conflix.Common.Swagger
import Servant

type API =
    SwaggerTag "Registration"
        :> "register"
        :> Summary "Register a new video"
        :> ReqBody '[JSON] RegistrationDTO
        :> PostCreated '[JSON] RegistrationResponse

endpoints :: ServerT API AppM
endpoints dto = do
    eres <- register dto
    case eres of
        Right res -> pure res
        Left err -> throwError $ mkError Conflict $ fmtRegistrationError err
