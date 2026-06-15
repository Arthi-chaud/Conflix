{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Sort (Sort (..), SortOrder (..), toOrder) where

import Conflix.Api.Models.Internal.Utils
import Data.Swagger
import GHC.Generics
import Lens.Micro
import Rel8

data SortOrder = Asc | Desc deriving (Eq, Show, Generic)

toOrder :: (DBOrd a) => SortOrder -> Order (Expr a)
toOrder = \case
    Asc -> asc
    Desc -> desc

$(deriveFromHttpApiDataAndParamSchemaForEnum ''SortOrder ["asc", "desc"])
instance ToSchema SortOrder

data Sort k = Sort {sort :: k, order :: SortOrder} deriving (Eq, Show)
