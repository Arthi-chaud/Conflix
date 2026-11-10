{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Sort (Sort (..), SortOrder (..), toOrder, SortKey (..)) where

import Conflix.Api.Models.Internal.Enum
import Conflix.Api.Models.Internal.Utils
import Data.Kind (Type)
import GHC.Generics
import qualified Rel8 as R

data SortOrder = Asc | Desc deriving stock (Eq, Show, Bounded, Enum, Generic)

toOrder :: (R.DBOrd a) => SortOrder -> R.Order (R.Expr a)
toOrder = \case
    Asc -> R.asc
    Desc -> R.desc

instance StrEnum SortOrder where
    toString = \case
        Asc -> "asc"
        Desc -> "desc"

deriveEnumParser ''SortOrder
deriveEnumSerialiser ''SortOrder

data Sort k = Sort {sortBy :: k, order :: SortOrder} deriving stock (Eq, Show)

class SortKey a where
    type Table a :: (Type -> Type) -> Type
    sort :: (b -> (Table a) R.Expr) -> Sort a -> R.Order b
    defaultSort :: (b -> (Table a) R.Expr) -> R.Order b
