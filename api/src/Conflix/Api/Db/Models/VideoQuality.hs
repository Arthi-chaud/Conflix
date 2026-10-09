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
    | OtherVideoQuality
    deriving stock (Eq, Show, Generic, Bounded, Enum)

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
