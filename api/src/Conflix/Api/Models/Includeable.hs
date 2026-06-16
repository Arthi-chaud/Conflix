{-# LANGUAGE DeriveFunctor #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Api.Models.Includeable (Includeable (..), fromMaybe, With) where

import Data.Proxy
import qualified Data.Set as S
import Data.Swagger
import qualified Data.Text as T
import GHC.Generics
import Servant

data Includeable a = NotIncluded | Included a deriving (Eq, Show, Functor, Generic)

fromMaybe :: Maybe a -> Includeable a
fromMaybe = \case
    Nothing -> NotIncluded
    Just a -> Included a

instance forall a. (ToSchema a) => ToSchema (Includeable a) where
    -- TODO: Add comment to explain that this field might not always be present
    declareNamedSchema _ = declareNamedSchema (Proxy :: Proxy a)

-- | A collection of include keys
type With a = S.Set a

instance (Ord a, FromHttpApiData a) => FromHttpApiData (With a) where
    parseQueryParam text = S.fromList <$> mapM parseQueryParam elems
      where
        elems = filter (not . T.null) $ T.split (',' ==) text
