module Conflix.Api.Endpoints (Endpoints, endpoints) where

import Conflix.Api.App
import qualified Conflix.Api.Endpoints.Artist as Artist
import qualified Conflix.Api.Endpoints.File as File
import qualified Conflix.Api.Endpoints.Image as Image
import qualified Conflix.Api.Endpoints.Index as Index
import Servant hiding (Endpoints)

type Endpoints = Index.API :<|> Artist.API :<|> Image.API :<|> File.API

endpoints :: Servant.ServerT Endpoints AppM
endpoints = Index.endpoints :<|> Artist.endpoints :<|> Image.endpoints :<|> File.endpoints
