module Conflix.Api.Endpoints.Index (API, server) where

import Conflix.Common.BuildInfo
import Data.Aeson
import GHC.Generics
import Servant

type API = Get '[JSON] IndexResponse

data IndexResponse = IndexResponse
    { message :: String
    , version :: String
    }
    deriving (Eq, Show, Generic)

instance ToJSON IndexResponse

server :: Server API
server = return $ IndexResponse "Welcome to Conflix's API" $$buildTagOrCommit
