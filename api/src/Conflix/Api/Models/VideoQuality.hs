{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.VideoQuality (VideoQuality (..)) where

import Conflix.Api.Db.Models.VideoQuality
import Data.Aeson
import Data.Char (toLower)
import qualified Data.OpenApi.Schema as OpenApi
import qualified Data.Text as T

_encodeVideoQuality :: String -> String
_encodeVideoQuality [] = []
_encodeVideoQuality s@(c : cs)
    | s == "Other" = "other"
    | c == 'K' || c == 'P' = cs ++ [toLower c]
    | otherwise = s

instance ToJSON VideoQuality where
    toJSON = String . T.pack . _encodeVideoQuality . show

instance FromJSON VideoQuality where
    parseJSON (String s) = case s of
        "8k" -> pure K8
        "4k" -> pure K4
        "2k" -> pure K2
        "1080p" -> pure P1080
        "720p" -> pure P720
        "576p" -> pure P576
        "480p" -> pure P480
        "360p" -> pure P360
        "240p" -> pure P240
        "other" -> pure OtherVideoQuality
        _ -> fail "Invalid value for video quality"
    parseJSON v = fail $ "Expected a string, got: " ++ show v

instance OpenApi.ToSchema VideoQuality where
    declareNamedSchema =
        OpenApi.genericDeclareNamedSchema $
            OpenApi.defaultSchemaOptions
                { OpenApi.fieldLabelModifier = _encodeVideoQuality
                }
