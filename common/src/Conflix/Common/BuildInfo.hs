module Conflix.Common.BuildInfo (buildTagOrCommit) where

import System.Environment.Blank (getEnvDefault)

buildTagOrCommit :: IO String
buildTagOrCommit = getEnvDefault "VERSION" "unknown"
