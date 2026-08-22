module Main (main) where

import Conflix.Common.Image
import Conflix.Common.Logger
import Conflix.Common.Port
import Conflix.Common.Server (errorFormatters, logRequest, onShutdown, swaggerDoc)
import Conflix.Images.App (AppM, State (State))
import Conflix.Images.Endpoints as Conflix
import Control.Monad.Reader
import Network.Wai
import Network.Wai.Handler.Warp
import Servant hiding (Endpoints)
import Servant.Swagger.UI

type API = SwaggerSchemaUI "swagger" "swagger.json" :<|> Endpoints

server :: ServerT API AppM
server = swaggerSchemaUIServerT (swaggerDoc @Endpoints "Conflix Images") :<|> Conflix.endpoints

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
    withStdoutLogger "Images" logLevel $ \logMsg -> do
        let settings =
                setInstallShutdownHandler (onShutdown logMsg) $
                    setBeforeMainLoop (logMsg LogInfo "Image Server is ready" ["port" .= port]) $
                        setLogger (\req st _ -> logRequest req st logMsg) $
                            setPort port defaultSettings

        runSettings settings (app $ State imgDir)
