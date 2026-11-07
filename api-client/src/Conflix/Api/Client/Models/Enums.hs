{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Client.Models.Enums (
    ExtraType (..),
    MovieType (..),
) where

import qualified Data.Aeson as Aeson

data ExtraType
    = Trailer
    | Interview
    | BehindTheScenes
    | MusicVideo
    | AlternateView
    | Backdrops
    | Performance
    | OtherExtra
    deriving stock (Eq, Show)

instance Aeson.ToJSON ExtraType where
    toJSON = \case
        Trailer -> "trailer"
        Interview -> "interview"
        BehindTheScenes -> "behind_the_scenes"
        MusicVideo -> "music_video"
        AlternateView -> "alternate_view"
        Backdrops -> "backdrops"
        Performance -> "performance"
        OtherExtra -> "other"

data MovieType
    = Concert
    | Documentary
    | RealMovie
    | OtherMovie

instance Aeson.ToJSON MovieType where
    toJSON = \case
        Concert -> "concert"
        Documentary -> "documentary"
        RealMovie -> "movie"
        OtherMovie -> "other"
