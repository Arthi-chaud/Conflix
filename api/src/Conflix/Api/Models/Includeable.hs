{-# LANGUAGE DeriveFunctor #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Api.Models.Includeable (Includeable (..), fromMaybe, With) where

import Data.Proxy
import qualified Data.Set as S
import Data.Swagger
import Data.Swagger.Internal.Schema
import qualified Data.Text as T
import GHC.Generics
import Servant

data Includeable a = NotIncluded | Included a deriving stock (Eq, Show, Functor, Generic)

fromMaybe :: Maybe a -> Includeable a
fromMaybe = \case
    Nothing -> NotIncluded
    Just a -> Included a

instance forall a. (ToSchema a) => ToSchema (Includeable a) where
    declareNamedSchema _ = declareNamedSchema (Proxy :: Proxy a)

-- | Says that 'Includeable' fields are not required fields (copied from the instance for Maybe)
instance {-# OVERLAPPING #-} (Selector s, ToSchema c) => GToSchema (S1 s (K1 i (Includeable c))) where
    gdeclareNamedSchema opts _ = fmap unnamed . withFieldSchema opts (Proxy2 :: Proxy2 s (K1 i (Includeable c))) False

-- | A collection of include keys
type With a = S.Set a

instance (Ord a, FromHttpApiData a) => FromHttpApiData (With a) where
    parseQueryParam text = S.fromList <$> mapM parseQueryParam elems
      where
        elems = filter (not . T.null) $ T.split (',' ==) text
