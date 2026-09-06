module Main (main) where

import Conflix.Common.Env
import Conflix.Common.Logger
import Conflix.Common.Port
import Conflix.Common.Server
import Conflix.Scanner.App
import qualified Conflix.Scanner.Endpoints as Conflix
import qualified Conflix.Scanner.FilePath as FilePath
import Conflix.Scanner.Job (withJobRunner)
import Conflix.Scanner.Path
import Conflix.Scanner.Path.GlobMatcher
import Conflix.Scanner.Path.PathSpec.Compiled
import Conflix.Scanner.Path.PathSpec.Type
import Conflix.Scanner.RootVideoDir
import Control.Monad
import Control.Monad.Reader
import qualified Data.Text as T
import Network.Wai.Handler.Warp
import Servant
import Servant.Swagger.UI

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
    videoDir <-
        getEnvNotNull "LIBRARY_ROOT"
            >>= either fail (pure . fromFilePath) . FilePath.fromText . T.pack
    apiUrl <- getEnvNotNull "API_URL"
    withStdoutLogger "Scanner" logLevel $ \logMsg -> do
        withJobRunner logMsg $ \taskRunner -> do
            withJobRunner logMsg $ \thumbnailJobRunner -> do
                pathMatchers <- readPathMatchers logMsg
                let settings =
                        setInstallShutdownHandler (onShutdown logMsg) $
                            setBeforeMainLoop (logMsg LogInfo "Scanner is ready" ["port" .= port]) $
                                setLogger (\req st _ -> logRequest req st logMsg) $
                                    setPort port defaultSettings

                runSettings settings (app $ MkState logMsg pathMatchers taskRunner thumbnailJobRunner videoDir apiUrl)

readPathMatchers :: Logger -> IO PathMatchers
readPathMatchers logMsg =
    pathMatchersFromEnv >>= \case
        Left err -> do
            logMsg LogAttention err []
            fail "Failed to parse path specs"
        Right matchers ->
            matchers <$ do
                logMsg LogInfo "Parsed env var successfully" []
                forM_ matchers.globs $ \glob ->
                    logMsg
                        LogTrace
                        "Found glob"
                        [ "value" .= show glob.pattern_
                        , "type" .= show glob.type_
                        ]

                forM_ matchers.pathSpecs $ \spec ->
                    logMsg
                        LogTrace
                        "Found path spec"
                        [ "value" .= show spec.pathSpec.ast
                        , "type" .= show spec.pathSpec.type_
                        ]
