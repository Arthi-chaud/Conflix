{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE TypeFamilies #-}

module Conflix.Api.Endpoints.Internal.Utils (
    SortQueryParam,
    SortParam (..),
    toSort,
) where

import Conflix.Api.Models.Sort (Sort (..), SortOrder (..))
import Data.Maybe (fromMaybe)
import Data.Swagger
import GHC.Generics
import GHC.TypeLits (Symbol)
import Servant.QueryParam.OpenApi.Record ()
import Servant.QueryParam.Record (RecordParam)
import Servant.QueryParam.Server.Record ()
import Servant.QueryParam.TypeLevel

data KeepPrefixExp :: Symbol -> Exp Symbol
type instance Eval (KeepPrefixExp sym) = sym

data SortParam k = SortParam {sort :: Maybe k, order :: Maybe SortOrder} deriving (Eq, Show, Generic, ToSchema)

toSort :: SortParam k -> k -> Sort k
toSort (SortParam key o) k = Sort (fromMaybe k key) (fromMaybe Asc o)

type SortQueryParam key = RecordParam KeepPrefixExp (SortParam key)
