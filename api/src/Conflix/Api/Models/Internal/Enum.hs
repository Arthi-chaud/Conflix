{-# LANGUAGE UndecidableInstances #-}

module Conflix.Api.Models.Internal.Enum (StrEnum (..)) where

import Data.String

class StrEnum e where
    toString :: (IsString s) => e -> s
