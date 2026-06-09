{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.VideoQuality (VideoQuality (..)) where

import Conflix.Api.Db.Models.Internal.TH (makeDBEnum)
import GHC.Generics

data VideoQuality
    = K8
    | K4
    | K2
    | P1080
    | P720
    | P576
    | P480
    | P360
    | P240
    | Other
    deriving (Eq, Generic)

instance Show VideoQuality where
    show = \case
        K8 -> "8k"
        K4 -> "4k"
        K2 -> "2k"
        P1080 -> "1080p"
        P720 -> "720p"
        P576 -> "576p"
        P480 -> "480p"
        P360 -> "360p"
        P240 -> "240p"
        Other -> "other"

makeDBEnum
    ''VideoQuality
    "video_quality"
    [ "8k"
    , "4k"
    , "2k"
    , "1080p"
    , "720p"
    , "576p"
    , "480p"
    , "360p"
    , "240p"
    , "other"
    ]
