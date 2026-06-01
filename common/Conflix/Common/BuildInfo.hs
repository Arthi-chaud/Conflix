module Conflix.Common.BuildInfo (buildTagOrCommit) where

import GitHash
import Language.Haskell.TH

-- | Looks up (at compile time) the current commit hash or the git tag
buildTagOrCommit :: Code Q String
buildTagOrCommit = unsafeCodeCoerce $ litE $ stringL $ giTag gi
  where
    gi = $$tGitInfoCwd
