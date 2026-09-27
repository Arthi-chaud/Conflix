module Conflix.Api.Client.Models.Event (Event (..), EventTarget (..), ResourceType (..)) where

import Data.Aeson
import qualified Data.Aeson as Aeson
import qualified Data.Text as T
import Data.UUID (UUID)

data ResourceType = Movie | Artist | Package deriving stock (Show)

instance FromJSON ResourceType where
    parseJSON = Aeson.withText "Resource Type" $ \case
        "movie" -> pure Movie
        "artist" -> pure Artist
        "package" -> pure Package
        _ -> fail "Unknown resource type"

data EventTarget = EventTarget
    { uuid :: UUID
    , name :: T.Text
    , resourceType :: ResourceType
    }

instance Aeson.FromJSON EventTarget where
    parseJSON = Aeson.withObject "Event Target" $ \obj ->
        EventTarget
            <$> obj .: "id"
            <*> obj .: "name"
            <*> obj .: "type"

newtype Event = Created EventTarget

instance Aeson.FromJSON Event where
    parseJSON = Aeson.withObject "Event" $ \obj -> do
        (obj .: "event") >>= \case
            String "created" -> do
                payload <- obj .: "payload"
                Created <$> parseJSON payload
            _ -> fail "Expected event type to be 'created'"
