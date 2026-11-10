{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Api.Repos.Internal.Utils (paginate, sortWith, ifWith, ifFilter, join_, joinM_, joinInclude, joinIncludeM) where

import Conflix.Api.Models.Includeable
import Conflix.Api.Models.Pagination
import Conflix.Api.Models.Sort as Sort
import Control.Monad
import Data.Set
import Rel8

ifWith :: (Ord key, Rel8.Table Expr a) => key -> With key -> Query a -> Query (MaybeTable Expr a)
ifWith k ks q = if k `member` ks then optional q else optional mempty

join_ :: (DBEq b, Rel8able a) => TableSchema (a Name) -> (a Expr -> Expr b) -> Expr b -> Query (a Expr)
join_ schema getter on_ = do
    item <- each schema
    where_ $ getter item ==. on_
    return item

joinM_ :: (DBEq b, Rel8able a) => TableSchema (a Name) -> (a Expr -> Expr b) -> Expr (Maybe b) -> Query (MaybeTable Expr (a Expr))
joinM_ schema getter on_ = optional $ do
    item <- each schema
    where_ $ nullify (getter item) ==? on_
    return item

joinInclude :: (Ord key, DBEq b, Rel8able a) => key -> Set key -> TableSchema (a Name) -> (a Expr -> Expr b) -> Expr b -> Query (MaybeTable Expr (a Expr))
joinInclude k ks schema getter on_ = ifWith k ks $ join_ schema getter on_

joinIncludeM :: (Ord key, DBEq b, Rel8able a) => key -> Set key -> TableSchema (a Name) -> (a Expr -> Expr b) -> Expr (Maybe b) -> Query (MaybeTable Expr (MaybeTable Expr (a Expr)))
joinIncludeM k ks schema getter on_ = ifWith k ks $ joinM_ schema getter on_

paginate :: Maybe Pagination -> Query a -> Query a
paginate = \case
    Nothing -> id
    Just (Pagination{..}) -> limit pageSize . offset skip

sortWith :: forall a k table. (SortKey k, table ~ Sort.Table k) => Maybe (Sort k) -> (a -> table Expr) -> Query a -> Query a
sortWith msort f = orderBy (maybe mempty (sort f) msort <> defaultSort @k f)

ifFilter :: (filter -> Maybe a) -> Maybe filter -> (a -> Query ()) -> Query ()
ifFilter get filtr = forM_ (filtr >>= get)
