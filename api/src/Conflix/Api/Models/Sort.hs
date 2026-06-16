{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Sort (Sort (..), SortOrder (..), toOrder, SortKey (..)) where

import Conflix.Api.Models.Internal.Utils
import Data.Kind (Type)
import Data.Swagger
import GHC.Generics
import Lens.Micro
import qualified Rel8 as R

data SortOrder = Asc | Desc deriving (Eq, Show, Generic)

toOrder :: (R.DBOrd a) => SortOrder -> R.Order (R.Expr a)
toOrder = \case
    Asc -> R.asc
    Desc -> R.desc

$(deriveFromHttpApiDataAndParamSchemaForEnum ''SortOrder ["asc", "desc"])
instance ToSchema SortOrder

data Sort k = Sort {sortBy :: k, order :: SortOrder} deriving (Eq, Show)

class SortKey a where
    type Table a :: (Type -> Type) -> Type
    sort :: Sort a -> R.Order ((Table a) R.Expr)
    defaultSort :: R.Order ((Table a) R.Expr)
