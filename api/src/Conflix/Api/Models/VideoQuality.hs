{-# OPTIONS_GHC -Wno-orphans #-}

module Conflix.Api.Models.VideoQuality (VideoQuality (..)) where

import Conflix.Api.Db.Models.VideoQuality
import Data.Aeson
import Data.Swagger

instance ToJSON VideoQuality

instance ToSchema VideoQuality
