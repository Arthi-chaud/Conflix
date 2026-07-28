module Main (main) where

import Conflix.Common.Logger
import Conflix.Common.Port
import Conflix.Scanner.Path (pathProcessorsFromEnv)
import Conflix.Scanner.Path.GlobMatcher
import Conflix.Scanner.Path.PathSpec.Compiled
import Conflix.Scanner.Path.PathSpec.Type
import Control.Concurrent
import Control.Monad

main :: IO ()
main = do
    _ <- readEnvPort 80
    logLevel <- readEnvMinLogLevel
    withStdoutLogger "Scanner" logLevel $ \runLog -> do
        _ <- readPathProcessors runLog
        threadDelay 1000000000

readPathProcessors :: RunLogger () -> IO ([GlobMatcher], [CompiledPathSpec])
readPathProcessors runLog =
    pathProcessorsFromEnv >>= \case
        Left err -> do
            runLog (logAttention_ err)
            fail "Failed to parse path specs"
        Right res@(globs, specs) -> do
            runLog $ logInfo_ "Parsed env var successfully"
            forM_ globs $ \glob ->
                runLog
                    $ logInfo
                        "Found glob"
                    $ object
                        [ "value" .= show glob.pattern_
                        , "type" .= show glob.type_
                        ]

            forM_ specs $ \spec ->
                runLog
                    $ logInfo
                        "Found path spec"
                    $ object
                        [ "value" .= show spec.pathSpec.ast
                        , "type" .= show spec.pathSpec.type_
                        ]
            return res
