{-# LANGUAGE DataKinds #-}

module Main (main) where

import qualified Conflix.Api.Endpoints.Index as Index
import Network.Wai.Handler.Warp
import Servant

type API = Index.API

server :: Server API
server = Index.server

api :: Proxy API
api = Proxy

app :: Application
app = serve api server

main :: IO ()
main = run 8081 app
