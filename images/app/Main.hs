module Main (main) where

import Conflix.Common.Image
import Conflix.Common.Logger
import Conflix.Common.Port
import Conflix.Common.Server (errorFormatters, logRequest, onShutdown, swaggerDoc)
import Conflix.Images.Endpoints as Conflix
import Network.Wai
import Network.Wai.Handler.Warp
import Servant hiding (Endpoints)
import Servant.Swagger.UI

type API = SwaggerSchemaUI "swagger" "swagger.json" :<|> Endpoints

server :: Server API
server = swaggerSchemaUIServerT (swaggerDoc @Endpoints "Conflix Images") :<|> Conflix.endpoints

api :: Proxy API
api = Proxy

app :: Application
app = serveWithContext api (errorFormatters :. EmptyContext) server

main :: IO ()
main = do
    port <- readEnvPort 80
    logLevel <- readEnvMinLogLevel
    imgDir <- readEnvImgDir
    checkImgDir imgDir True
    withStdoutLogger "Images" logLevel $ \runLog -> do
        let settings =
                setInstallShutdownHandler (onShutdown runLog) $
                    setBeforeMainLoop (runLog (logInfo "Image Server is ready" (object ["port" .= port]))) $
                        setLogger (\req st _ -> runLog $ logRequest req st) $
                            setPort port defaultSettings

        runSettings settings app
