{-# LANGUAGE FlexibleContexts #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

module Main (main) where

import Conflix.Api.App
import Conflix.Api.Db.Setup
import qualified Conflix.Api.Endpoints.Artist as Artist
import qualified Conflix.Api.Endpoints.Index as Index
import Conflix.Common.BuildInfo
import Conflix.Common.Logger
import Conflix.Common.Port
import Control.Monad (void)
import Control.Monad.Morph
import Control.Monad.Trans.Reader (runReaderT)
import Data.Aeson
import Data.Aeson.Key
import Data.Bifunctor (first)
import qualified Data.ByteString.Char8 as BS
import Data.Scientific
import Data.Swagger hiding (port)
import qualified Data.Text as T
import Data.Text.Encoding
import Lens.Micro
import Network.HTTP.Types.Status
import Network.Wai
import Network.Wai.Handler.Warp
import Servant
import Servant.API.ContentTypes
import Servant.Swagger
import Servant.Swagger.UI
import System.Posix (Handler (Catch), installHandler, sigINT)

type API = Index.API :<|> Artist.API
type APIWithSwagger = SwaggerSchemaUI "swagger" "swagger.json" :<|> API

server :: ServerT APIWithSwagger AppM
server = swaggerSchemaUIServerT swaggerDoc :<|> Index.endpoints :<|> Artist.endpoints

api :: Proxy APIWithSwagger
api = Proxy

app :: State -> Application
app s = serveWithContext api (errorFormatters :. EmptyContext) $ hoistServer api (`runReaderT` s) server

main :: IO ()
main = do
    port <- readEnvPort 80
    logLevel <- readEnvMinLogLevel
    withStdoutLogger "API" logLevel $ \runLog -> lift $ do
        withDbPool runLog $ \pool -> do
            let settings =
                    setInstallShutdownHandler (setupShutdownHandler runLog) $
                        setBeforeMainLoop (runLog (logInfo "API is ready" (object ["port" .= port]))) $
                            setLogger (\req st _ -> runLog $ logRequest req st) $
                                setPort port defaultSettings

            applyMigrations runLog pool
            runSettings settings (app $ MkState runLog pool)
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
            ( first
                fromString
                <$> [ ("method", String $ decodeUtf8Lenient $ requestMethod req)
                    , ("query", String $ decodeUtf8Lenient $ rawQueryString req)
                    , ("status", Number $ scientific (fromIntegral $ statusCode st) 0)
                    , ("agent", maybe Null (String . decodeUtf8Lenient) $ requestHeaderUserAgent req)
                    ]
            )

-- TODO: When the server is run in prod, specify to swagger the base path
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
