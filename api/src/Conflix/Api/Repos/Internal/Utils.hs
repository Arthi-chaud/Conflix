module Conflix.Api.Repos.Internal.Utils (includeIf) where

import Data.Set
import Rel8

includeIf :: (Ord key, Table Expr a) => key -> Set key -> Query a -> Query (MaybeTable Expr a)
includeIf k ks q = if k `member` ks then optional q else optional mempty

-- TODO: Move paginate + order here
