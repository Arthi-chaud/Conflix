{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# LANGUAGE UndecidableInstances #-}

module Servant.Swagger.Record () where

import Data.Proxy
import Servant
import Servant.QueryParam.Record
import Servant.Swagger

instance (HasSwagger (UnRecordParam mod (RecordParam mod a :> api))) => HasSwagger (RecordParam mod a :> api) where
    toSwagger _ = toSwagger (Proxy :: Proxy (UnRecordParam mod (RecordParam mod a :> api)))
