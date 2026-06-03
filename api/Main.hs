{-# LANGUAGE FlexibleContexts #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

module Main (main) where

import Conflix.Api.App
import qualified Conflix.Api.Endpoints.Artist as Artist
import qualified Conflix.Api.Endpoints.Index as Index
import Conflix.Common.BuildInfo
import Conflix.Common.Logger
import Conflix.Common.Port
import Control.Monad.Morph
import Control.Monad.Trans.Reader (runReaderT)
import Data.Aeson
import Data.Aeson.Key
import Data.Bifunctor (Bifunctor (bimap))
import Data.Swagger hiding (port)
import qualified Data.Text as T
import Data.Text.Encoding
import Lens.Micro
import Network.HTTP.Types.Status
import Network.Wai
import Network.Wai.Handler.Warp
import Servant
import Servant.Swagger
import Servant.Swagger.UI

type API = Index.API :<|> Artist.API
type APIWithSwagger = SwaggerSchemaUI "swagger" "swagger.json" :<|> API

server :: ServerT APIWithSwagger AppM
server = swaggerSchemaUIServerT swaggerDoc :<|> Index.endpoints :<|> Artist.endpoints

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

app :: State -> Application
app s = serve api $ hoistServer api (`runReaderT` s) server

main :: IO ()
main = do
    -- TODO: When the server is run in prod, specify to swagger the base path
    port <- readEnvPort 80
    logLevel <- readEnvMinLogLevel
    withStdoutLogger "API" logLevel $ \runLog -> do
        let settings = setLogger (\req st _ -> runLog $ logRequest req st) $ setPort port defaultSettings
            state = MkState runLog
        lift $ runSettings settings (app state)
  where
    logRequest req st =
        logTrace
            (decodeUtf8Lenient $ rawPathInfo req)
            $ object
                ( bimap
                    fromString
                    String
                    <$> [ ("method", decodeUtf8Lenient $ requestMethod req)
                        , ("query", decodeUtf8Lenient $ rawQueryString req)
                        , ("status", T.pack $ show $ statusCode st) -- TODO: Shows as string, should be number
                        , ("agent", maybe "null" decodeUtf8Lenient $ requestHeaderUserAgent req)
                        ]
                )
