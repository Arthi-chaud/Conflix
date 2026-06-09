{-# LANGUAGE DeriveFunctor #-}
{-# LANGUAGE RankNTypes #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Api.Models.Includeable (Includeable (..), fromMaybe) where

import Data.Aeson (ToJSON (..))
import qualified Data.Aeson as Aeson
import Data.Proxy
import Data.Swagger
import GHC.Generics

data Includeable a = NotIncluded | Included a deriving (Eq, Show, Functor, Generic)

instance (ToJSON a) => ToJSON (Includeable a) where
    toJSON = \case
        NotIncluded -> Aeson.Null
        Included a -> toJSON a
    omitField = \case
        NotIncluded -> False
        _ -> True

fromMaybe :: Maybe a -> Includeable a
fromMaybe = \case
    Nothing -> NotIncluded
    Just a -> Included a

instance forall a. (ToSchema a) => ToSchema (Includeable a) where
    -- TODO: Add comment to explain that this field might not always be present
    declareNamedSchema _ = declareNamedSchema (Proxy :: Proxy a)
