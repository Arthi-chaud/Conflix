module Conflix.Api.Models.Pagination (Pagination (..), defaultPageSize) where

import GHC.Generics

data Pagination = Pagination {pageSize :: Word, skip :: Word} deriving stock (Eq, Show, Generic)

defaultPageSize :: Word
defaultPageSize = 20
