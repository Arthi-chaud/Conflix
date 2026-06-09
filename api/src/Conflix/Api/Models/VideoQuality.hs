{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.VideoQuality (VideoQuality (..)) where

import Conflix.Api.Db.Models.VideoQuality
import Data.Aeson
import Data.Char (toLower)
import Data.Swagger
import qualified Data.Swagger.Schema as Schema
import qualified Data.Text as T

_encodeVideoQuality :: String -> String
_encodeVideoQuality [] = []
_encodeVideoQuality s@(c : cs)
    | s == "Other" = "other"
    | c == 'K' || c == 'P' = cs ++ [toLower c]
    | otherwise = s

instance ToJSON VideoQuality where
    toJSON = String . T.pack . _encodeVideoQuality . show

instance ToSchema VideoQuality where
    declareNamedSchema =
        Schema.genericDeclareNamedSchema $
            Schema.defaultSchemaOptions{Schema.fieldLabelModifier = _encodeVideoQuality}
