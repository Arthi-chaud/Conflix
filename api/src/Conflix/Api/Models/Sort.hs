{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Sort (SortOrder (..), toOrder) where

import Conflix.Api.Models.Internal.Utils
import Data.Swagger
import GHC.Generics
import Lens.Micro
import Rel8

data SortOrder = Asc | Desc deriving (Generic)

toOrder :: (DBOrd a) => SortOrder -> Order (Expr a)
toOrder = \case
    Asc -> asc
    Desc -> desc

$(deriveFromHttpApiDataAndParamSchemaForEnum ''SortOrder ["asc", "desc"])
