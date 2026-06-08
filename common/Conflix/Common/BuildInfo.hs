module Conflix.Common.BuildInfo (buildTagOrCommit) where

import GitHash
import Language.Haskell.TH

-- | Looks up (at compile time) the current commit hash or the git tag
buildTagOrCommit :: Code Q String
buildTagOrCommit = [||let gi = $$tGitInfoCwd in giTag gi||]
