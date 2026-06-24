module Conflix.Api.Repos.Common (isResourceId) where

import Conflix.Api.Repos.MonadDb
import Data.Maybe
import Data.UUID
import Rel8

isResourceId :: (MonadDb m, Rel8able a) => TableSchema (a Name) -> (a Expr -> Expr UUID) -> UUID -> m Bool
isResourceId schema fId aid = fmap isJust $ withDb $ runMaybe $ select $ do
    aid' <- fId <$> each schema
    where_ (aid' ==. lit aid)
    return $ lit True
