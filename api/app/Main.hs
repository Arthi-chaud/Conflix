{-# LANGUAGE FlexibleContexts #-}
{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import Conflix.Api.App
import Conflix.Api.Db.Setup
import Conflix.Api.Endpoints as Conflix
import Conflix.Api.ImageProcessor
import Conflix.Common.Image (checkImgDir, readEnvImgDir)
import Conflix.Common.Logger
import Conflix.Common.Port
import Control.Concurrent.MVar
import Control.Monad (void)
import Control.Monad.Reader (runReaderT)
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
import System.Posix (Handler (Catch), installHandler, sigINT)

type API = SwaggerSchemaUI "swagger" "swagger.json" :<|> Conflix.Endpoints

server :: ServerT API AppM
server = swaggerSchemaUIServerT swaggerDoc :<|> Conflix.endpoints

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
    withStdoutLogger "API" logLevel $ \runLog -> do
        withDbPool runLog $ \pool ->
            withImageProcessor runLog pool imgDir $ \imgProc -> do
                let settings =
                        setInstallShutdownHandler (setupShutdownHandler runLog) $
                            setBeforeMainLoop (runLog (logInfo "API is ready" (object ["port" .= port]))) $
                                setLogger (\req st _ -> runLog $ logRequest req st) $
                                    setPort port defaultSettings

                applyMigrations runLog pool
                mVar <- newEmptyMVar
                runSettings settings (app $ MkState runLog pool imgProc mVar)
  where
    setupShutdownHandler runLog closeSocket =
        void $
            installHandler sigINT (Catch $ shutdownHandler runLog closeSocket) Nothing
    -- TODO: Test in prod docker
    shutdownHandler runLog closeSocket = runLog (logAttention_ "Shutting down...") >> closeSocket

-- Config + Utils

errorFormatters :: ErrorFormatters
errorFormatters =
    defaultErrorFormatters
        { bodyParserErrorFormatter = const errorFormatter
        , urlParseErrorFormatter = const errorFormatter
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
    toSwagger (Proxy :: Proxy Conflix.Endpoints)
        & info
            . title
            .~ "Conflix API"
