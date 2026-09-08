{-# LANGUAGE FlexibleContexts #-}
{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import Conflix.Api.App
import Conflix.Api.Db.Lock
import Conflix.Api.Db.Setup
import Conflix.Api.Endpoints as Conflix
import Conflix.Api.ImageProcessor
import Conflix.Common.Image (checkImgDir, readEnvImgDir)
import Conflix.Common.Logger
import Conflix.Common.Mq
import Conflix.Common.Port
import Conflix.Common.Server (errorFormatters, logRequest, onShutdown, swaggerDoc)
import Control.Monad.Reader (runReaderT)
import Network.Wai
import Network.Wai.Handler.Warp
import Servant
import Servant.Swagger.Record ()
import Servant.Swagger.UI

type API = SwaggerSchemaUI "swagger" "swagger.json" :<|> Conflix.Endpoints

server :: ServerT API AppM
server = swaggerSchemaUIServerT (swaggerDoc @Conflix.Endpoints "Conflix API") :<|> Conflix.endpoints

api :: Proxy API
api = Proxy

app :: State -> Application
app s = serveWithContext api (errorFormatters :. EmptyContext) $ hoistServer api (`runReaderT` s) server

main :: IO ()
main = do
    port <- readEnvPort 80
    logLevel <- readEnvMinLogLevel
    imgDir <- readEnvImgDir
    checkImgDir imgDir True
    dbLock <- newDbLock
    withStdoutLogger "API" logLevel $ \logMsg -> do
        withDbPool logMsg $ \pool -> do
            withMq logMsg $ \mq -> do
                withImageProcessor logMsg pool dbLock imgDir $ \imgProc -> do
                    let settings =
                            setInstallShutdownHandler (onShutdown logMsg) $
                                setBeforeMainLoop (logMsg LogInfo "API is ready" ["port" .= port]) $
                                    setLogger (\req st _ -> logRequest req st logMsg) $
                                        setPort port defaultSettings

                    applyMigrations logMsg pool
                    runSettings settings (app $ MkState logMsg pool imgProc imgDir dbLock mq)
