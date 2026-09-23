{-# LANGUAGE DataKinds #-}
{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE MultiParamTypeClasses #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeFamilies #-}

module Conflix.Common.OpenApi (OpenApiTag) where

import Data.Function
import Data.OpenApi hiding (HasServer)
import Data.Text
import Data.Typeable
import GHC.TypeLits
import Servant ((:>))
import Servant.OpenApi
import Servant.Server

-- | Allows tagging endpoints, and group them in the UI
--
-- Note: Copied from this comment: https://github.com/haskell-servant/servant-swagger/issues/73#issuecomment-417821140
data OpenApiTag (name :: Symbol)
    deriving stock (Typeable)

instance (HasServer api ctx) => HasServer (OpenApiTag name :> api) ctx where
    type ServerT (OpenApiTag name :> api) m = ServerT api m
    route _ = route (Proxy @api)
    hoistServerWithContext _ = hoistServerWithContext (Proxy @api)

instance
    (HasOpenApi api, KnownSymbol name) =>
    HasOpenApi (OpenApiTag name :> api)
    where
    toOpenApi _ = toOpenApi (Proxy @api) & applyTags [tag]
      where
        tag = Tag (pack $ symbolVal (Proxy @name)) Nothing Nothing
