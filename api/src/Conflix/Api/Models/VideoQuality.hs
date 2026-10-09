{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.VideoQuality (VideoQuality (..)) where

import Conflix.Api.Db.Models.VideoQuality
import Conflix.Api.Models.Internal.Enum
import Conflix.Api.Models.Internal.Utils

instance StrEnum VideoQuality where
    toString = \case
        K8 -> "8k"
        K4 -> "4k"
        K2 -> "2k"
        P1080 -> "1080p"
        P720 -> "720p"
        P576 -> "576p"
        P480 -> "480p"
        P360 -> "360p"
        P240 -> "240p"
        OtherVideoQuality -> "other"

$(deriveEnumSerialiser ''VideoQuality)
$(deriveEnumParser ''VideoQuality)
