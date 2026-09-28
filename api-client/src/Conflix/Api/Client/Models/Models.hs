module Conflix.Api.Client.Models.Models (Artist (..), Image (..)) where

import qualified Data.Aeson as Aeson
import qualified Data.Aeson.TH as Aeson
import qualified Data.Text as T

data Artist = Artist {name :: T.Text, image :: Maybe Image}

newtype Image = Image {hasFile :: Bool}

$(Aeson.deriveFromJSON Aeson.defaultOptions ''Image)
$(Aeson.deriveFromJSON Aeson.defaultOptions ''Artist)
