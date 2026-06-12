module Conflix.Api.Endpoints (Endpoints, endpoints) where

import Conflix.Api.App
import qualified Conflix.Api.Endpoints.Artist as Artist
import qualified Conflix.Api.Endpoints.Index as Index
import qualified Servant

type Endpoints = Index.API Servant.:<|> Artist.API

endpoints :: Servant.ServerT Endpoints AppM
endpoints = Index.endpoints Servant.:<|> Artist.endpoints
