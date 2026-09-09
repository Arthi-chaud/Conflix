module Conflix.Api.Mq.Class (MonadMq (..)) where

import qualified Data.Aeson as Aeson

class MonadMq m where
    sendToMq :: Aeson.Object -> m ()
