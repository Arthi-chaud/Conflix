{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Api.Repos.Internal.Utils (paginate, sortWith, includeIf, ifFilter) where

import Conflix.Api.Models.Pagination
import Conflix.Api.Models.Sort as Sort
import Control.Monad
import Data.Set
import Rel8

includeIf :: (Ord key, Rel8.Table Expr a) => key -> Set key -> Query a -> Query (MaybeTable Expr a)
includeIf k ks q = if k `member` ks then optional q else optional mempty

paginate :: Maybe Pagination -> Query a -> Query a
paginate = \case
    Nothing -> id
    Just (Pagination{..}) -> limit pageSize . offset skip

sortWith :: forall k table. (SortKey k, table ~ Sort.Table k) => Maybe (Sort k) -> Query (table Expr) -> Query (table Expr)
sortWith msort = orderBy (maybe mempty sort msort <> defaultSort @k)

ifFilter :: (filter -> Maybe a) -> Maybe filter -> (a -> Query ()) -> Query ()
ifFilter get filtr = forM_ (filtr >>= get)
