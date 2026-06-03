{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

module Main (main) where

import qualified Conflix.Api.Endpoints.Artist as Artist
import qualified Conflix.Api.Endpoints.Index as Index
import Conflix.Common.BuildInfo
import Data.Swagger
import qualified Data.Text as T
import Lens.Micro
import Network.Wai.Handler.Warp
import Servant
import Servant.Swagger
import Servant.Swagger.UI

type API = Index.API :<|> Artist.API
type APIWithSwagger = SwaggerSchemaUI "swagger" "swagger.json" :<|> API

server :: Server APIWithSwagger
server = swaggerSchemaUIServer swaggerDoc :<|> Index.endpoints :<|> Artist.endpoints

swaggerDoc :: Swagger
swaggerDoc =
    toSwagger (Proxy :: Proxy API)
        & info
        . title
        .~ "Conflix API"
        & info
        . version
        .~ T.pack
            $$buildTagOrCommit

api :: Proxy APIWithSwagger
api = Proxy

app :: Application
app = serve api server

main :: IO ()
main = run 8081 app

-- TODO: Lookup port from env
-- TODO: When the server is run in prod, specify to swagger the base path
