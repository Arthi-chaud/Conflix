module Conflix.Api.Repos.Common (isResourceId, update, delete) where

import Conflix.Api.Db.Class
import Data.Maybe
import Data.UUID
import Rel8 hiding (delete, update)
import qualified Rel8 as R

isResourceId :: (MonadDb m, Rel8able a) => TableSchema (a Name) -> (a Expr -> Expr UUID) -> UUID -> m Bool
isResourceId schema fId aid = fmap isJust $ withDb $ runMaybe $ select $ do
    aid' <- fId <$> each schema
    where_ (aid' ==. lit aid)
    return $ lit True

update ::
    (MonadDb m, Rel8able a) =>
    TableSchema (a Name) ->
    (a Expr -> Expr UUID) ->
    (a Expr -> a Expr) ->
    UUID ->
    m ()
update schema getter setter resourceId =
    withDb $
        run_ $
            R.update $
                Update
                    { target = schema
                    , updateWhere = \_ a -> getter a ==. lit resourceId
                    , set = const setter
                    , returning = NoReturning
                    , from = pure ()
                    }

delete ::
    (MonadDb m, Rel8able a) =>
    TableSchema (a Name) ->
    (a Expr -> Expr UUID) ->
    UUID ->
    m ()
delete schema getter resourceId =
    withDb $
        run_ $
            R.delete $
                Delete
                    { from = schema
                    , using = pure ()
                    , deleteWhere = \_ e -> getter e ==. lit resourceId
                    , returning = NoReturning
                    }
