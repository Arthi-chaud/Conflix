module Conflix.Api.Endpoints.Internal.Utils (
    SortQueryParam,
    SortParam (..),
    toSort,
    PaginationParam (..),
    PaginationQueryParam,
    toPagination,
    IncludeQueryParam,
    toIncludes,
    FilterQueryParam,
) where

import Conflix.Api.Models.Includeable (With)
import Conflix.Api.Models.Pagination
import Conflix.Api.Models.Sort (Sort (..), SortOrder (..))
import Data.Maybe (fromMaybe)
import qualified Data.OpenApi as OpenApi
import GHC.Generics
import GHC.TypeLits (Symbol)
import Servant (QueryParam)
import Servant.QueryParam.OpenApi.Record ()
import Servant.QueryParam.Record (RecordParam)
import Servant.QueryParam.Server.Record ()
import Servant.QueryParam.TypeLevel

data KeepPrefixExp :: Symbol -> Exp Symbol
type instance Eval (KeepPrefixExp sym) = sym

data SortParam k = SortParam {sort_by :: Maybe k, order :: Maybe SortOrder} deriving stock (Eq, Show, Generic)
instance (OpenApi.ToSchema k) => OpenApi.ToSchema (SortParam k)

toSort :: SortParam k -> k -> Sort k
toSort (SortParam key o) k = Sort (fromMaybe k key) (fromMaybe Asc o)

type SortQueryParam key = RecordParam KeepPrefixExp (SortParam key)

data PaginationParam = PaginationParam
    { take :: Maybe Word
    , skip :: Maybe Word
    }
    deriving stock (Eq, Show, Generic)
instance OpenApi.ToSchema PaginationParam

toPagination :: PaginationParam -> Pagination
toPagination (PaginationParam mtake mskip) = Pagination (fromMaybe defaultPageSize mtake) (fromMaybe 0 mskip)

type PaginationQueryParam = RecordParam KeepPrefixExp PaginationParam

type IncludeQueryParam key = QueryParam "with" (With key)

toIncludes :: (Ord a) => Maybe (With a) -> With a
toIncludes = fromMaybe mempty

type FilterQueryParam filter = RecordParam KeepPrefixExp filter
