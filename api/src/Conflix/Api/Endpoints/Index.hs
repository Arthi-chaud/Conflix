module Conflix.Api.Endpoints.Index (API, server) where

import Conflix.Common.BuildInfo
import Data.Aeson
import Data.Swagger.Schema
import GHC.Generics
import Servant

type API = Summary "Index endpoint. Provides build number" :> Get '[JSON] IndexResponse

data IndexResponse = IndexResponse
    { message :: String
    , version :: String
    }
    deriving (Eq, Show, Generic)

instance ToJSON IndexResponse
instance ToSchema IndexResponse

server :: Server API
server = return $ IndexResponse "Welcome to Conflix's API" $$buildTagOrCommit
