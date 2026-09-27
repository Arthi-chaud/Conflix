module Conflix.Api.Client.Requests.Housekeeping (runHousekeeping) where

import Conflix.Api.Client.Requests.Internal
import Conflix.Api.Client.Type
import qualified Network.HTTP.Client as Http

runHousekeeping :: Api ()
runHousekeeping = toApi $ \apiUrl logger -> do
    initReq <- Http.parseRequest (apiUrl <> "/housekeeping")
    let req = initReq{Http.method = "POST"}
    emptyResponseRequest logger req
