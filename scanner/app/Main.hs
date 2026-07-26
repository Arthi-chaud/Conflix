module Main (main) where

import Conflix.Common.Logger
import Conflix.Common.Port
import Conflix.Scanner.Path (pathProcessorsFromEnv)
import Conflix.Scanner.Path.GlobMatcher
import Conflix.Scanner.Path.PathSpec.Compiled
import Control.Concurrent

main :: IO ()
main = do
    _ <- readEnvPort 80
    logLevel <- readEnvMinLogLevel
    withStdoutLogger "Scanner" logLevel $ \runLog -> do
        _ <- readPathProcessors runLog
        runLog (logInfo_ "Hello World") >> threadDelay 1000000000

readPathProcessors :: RunLogger () -> IO ([GlobMatcher], [CompiledPathSpec])
readPathProcessors runLog =
    pathProcessorsFromEnv >>= \case
        Left err -> do
            runLog (logAttention_ err)
            fail "Failed to parse path specs"
        Right res@(globs, specs) -> do
            runLog $
                logInfo "Parsed env var successfully" $
                    object
                        [ "globs" .= length globs
                        , "path_specs" .= length specs
                        ]
            pure res
