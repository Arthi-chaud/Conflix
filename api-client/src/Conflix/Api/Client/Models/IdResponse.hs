module Conflix.Api.Client.Models.IdResponse (IdResponse (..)) where

import Data.Aeson ((.:))
import qualified Data.Aeson as Aeson
import Data.UUID

newtype IdResponse = IdResponse {uuid :: UUID}
instance Aeson.FromJSON IdResponse where
    parseJSON = Aeson.withObject "Generic Response with Id" $
        \o -> IdResponse <$> o .: "id"
