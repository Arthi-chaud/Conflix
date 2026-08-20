module Main (main) where

import Conflix.Common.Logger
import Conflix.Common.Port
import Conflix.Common.Server
import Conflix.Scanner.App
import qualified Conflix.Scanner.Endpoints as Conflix
import Conflix.Scanner.Job (withJobRunner)
import Conflix.Scanner.Path
import Conflix.Scanner.Path.GlobMatcher
import Conflix.Scanner.Path.PathSpec.Compiled
import Conflix.Scanner.Path.PathSpec.Type
import Control.Monad
import Control.Monad.Reader
import Network.Wai.Handler.Warp
import Servant
import Servant.Swagger.UI
import System.Environment (getEnv)

type API = SwaggerSchemaUI "swagger" "swagger.json" :<|> Conflix.Endpoints

server :: ServerT API AppM
server =
    swaggerSchemaUIServerT (swaggerDoc @Conflix.Endpoints "Conflix Scanner")
        :<|> Conflix.endpoints

api :: Proxy API
api = Proxy

app :: State -> Application
app s =
    serveWithContext api (errorFormatters :. EmptyContext) $
        hoistServer api (`runReaderT` s) server

main :: IO ()
main = do
    port <- readEnvPort 80
    logLevel <- readEnvMinLogLevel
    videoDir <- getEnv "LIBRARY_ROOT"
    when (null videoDir) $ fail "Env var 'LIBRARY_ROOT' is empty"
    apiUrl <- getEnv "API_URL"
    when (null apiUrl) $ fail "Env var 'API_URL' is empty"
    withStdoutLogger "Scanner" logLevel $ \runLog -> do
        withJobRunner runLog $ \taskRunner -> do
            withJobRunner runLog $ \thumbnailJobRunner -> do
                pathMatchers <- readPathMatchers runLog
                let settings =
                        setInstallShutdownHandler (onShutdown runLog) $
                            setBeforeMainLoop (runLog (logInfo "Scanner is ready" (object ["port" .= port]))) $
                                setLogger (\req st _ -> runLog $ logRequest req st) $
                                    setPort port defaultSettings

                runSettings settings (app $ MkState runLog pathMatchers taskRunner thumbnailJobRunner videoDir apiUrl)

readPathMatchers :: RunLogger () -> IO PathMatchers
readPathMatchers runLog =
    pathMatchersFromEnv >>= \case
        Left err -> do
            runLog (logAttention_ err)
            fail "Failed to parse path specs"
        Right matchers ->
            matchers <$ do
                runLog $ logInfo_ "Parsed env var successfully"
                forM_ matchers.globs $ \glob ->
                    runLog
                        $ logTrace
                            "Found glob"
                        $ object
                            [ "value" .= show glob.pattern_
                            , "type" .= show glob.type_
                            ]

                forM_ matchers.pathSpecs $ \spec ->
                    runLog
                        $ logTrace
                            "Found path spec"
                        $ object
                            [ "value" .= show spec.pathSpec.ast
                            , "type" .= show spec.pathSpec.type_
                            ]
