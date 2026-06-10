module Conflix.Api.Models.Sort (SortOrder (..), toOrder) where

import Rel8

data SortOrder = Asc | Desc

toOrder :: (DBOrd a) => SortOrder -> Order (Expr a)
toOrder = \case
    Asc -> asc
    Desc -> desc

-- TODO: Parser + schema
