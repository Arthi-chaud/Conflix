module Main (main) where

import Conflix.Common.Image
import Conflix.Common.Logger
import Conflix.Common.Port
import Conflix.Images.Endpoint as Conflix
import Control.Monad (void)
import Data.Aeson
import qualified Data.ByteString.Char8 as BS
import Data.Scientific
import Data.Swagger hiding (port)
import Data.Text.Encoding
import Lens.Micro
import Network.HTTP.Types.Status
import Network.Wai
import Network.Wai.Handler.Warp
import Servant
import Servant.API.ContentTypes
import Servant.Swagger
import Servant.Swagger.Record ()
import Servant.Swagger.UI
import qualified System.Posix as Posix

type API = SwaggerSchemaUI "swagger" "swagger.json" :<|> Endpoint

server :: Server API
server = swaggerSchemaUIServerT swaggerDoc :<|> Conflix.endpoint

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
                setInstallShutdownHandler (setupShutdownHandler runLog) $
                    setBeforeMainLoop (runLog (logInfo "Image Server is ready" (object ["port" .= port]))) $
                        setLogger (\req st _ -> runLog $ logRequest req st) $
                            setPort port defaultSettings

        runSettings settings app
  where
    setupShutdownHandler runLog closeSocket =
        void $
            Posix.installHandler Posix.sigINT (Posix.Catch $ shutdownHandler runLog closeSocket) Nothing
    -- TODO: Test in prod docker
    shutdownHandler runLog closeSocket = runLog (logAttention_ "Shutting down...") >> closeSocket

errorFormatters :: ErrorFormatters
errorFormatters =
    defaultErrorFormatters
        { urlParseErrorFormatter = const errorFormatter
        , notFoundErrorFormatter = (`errorFormatter` "Route not found")
        }
  where
    errorFormatter req err =
        let
            value = object ["error" .= err]
            accH = getAcceptHeader req
         in
            case handleAcceptH (Proxy :: Proxy '[JSON]) accH value of
                Nothing -> err400{errBody = BS.fromStrict $ BS.pack err}
                Just (ctypeH, body) ->
                    err400
                        { errBody = body
                        , errHeaders = [("Content-Type", BS.toStrict ctypeH)]
                        }

logRequest :: Request -> Status -> LogT IO ()
logRequest req st =
    logTrace
        (decodeUtf8Lenient $ rawPathInfo req)
        $ object
            [ "method" .= decodeUtf8Lenient (requestMethod req)
            , "query" .= decodeUtf8Lenient (rawQueryString req)
            , "status" .= scientific (fromIntegral $ statusCode st) 0
            , "agent" .= maybe Null (String . decodeUtf8Lenient) (requestHeaderUserAgent req)
            ]

-- TODO: When the server is run in prod, specify to swagger the base path
swaggerDoc :: Swagger
swaggerDoc =
    toSwagger (Proxy :: Proxy Conflix.Endpoint)
        & info
            . title
            .~ "Conflix's Images"
