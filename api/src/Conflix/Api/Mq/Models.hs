{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Mq.Models (creationEvent, CreatedResourceType (..)) where

import Data.Aeson
import qualified Data.Aeson.KeyMap as KeyMap
import Data.Text (Text)
import Data.UUID (UUID)

data CreatedResourceType = Movie | Artist | Package

instance ToJSON CreatedResourceType where
    toJSON = \case
        Movie -> "movie"
        Artist -> "artist"
        Package -> "package"

creationEvent :: CreatedResourceType -> UUID -> Text -> Object
creationEvent ty uid name =
    KeyMap.fromList
        [ "event" .= ("created" :: Text)
        , "payload" .= object ["type" .= ty, "id" .= uid, "name" .= name]
        ]
