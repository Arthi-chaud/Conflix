module Conflix.Api.Models.Internal.Utils (toSnakeCase, dropPrefix) where

import Data.Aeson

toSnakeCase :: String -> String
toSnakeCase = camelTo2 '_'

dropPrefix :: String -> String -> String
dropPrefix = drop . length
