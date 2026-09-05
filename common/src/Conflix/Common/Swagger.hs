{-# LANGUAGE DataKinds #-}
{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE MultiParamTypeClasses #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeFamilies #-}

module Conflix.Common.Swagger (SwaggerTag) where

import Data.Function
import Data.Swagger
import Data.Text
import Data.Typeable
import GHC.TypeLits
import Servant ((:>))
import Servant.Server
import Servant.Swagger

-- | Allows tagging endpoints, and group them in the UI
--
-- Note: Copied from this comment: https://github.com/haskell-servant/servant-swagger/issues/73#issuecomment-417821140
data SwaggerTag (name :: Symbol)
    deriving stock (Typeable)

instance (HasServer api ctx) => HasServer (SwaggerTag name :> api) ctx where
    type ServerT (SwaggerTag name :> api) m = ServerT api m
    route _ = route (Proxy @api)
    hoistServerWithContext _ = hoistServerWithContext (Proxy @api)

instance
    (HasSwagger api, KnownSymbol name) =>
    HasSwagger (SwaggerTag name :> api)
    where
    toSwagger _ = toSwagger (Proxy @api) & applyTags [tag]
      where
        tag = Tag (pack $ symbolVal (Proxy @name)) Nothing Nothing
