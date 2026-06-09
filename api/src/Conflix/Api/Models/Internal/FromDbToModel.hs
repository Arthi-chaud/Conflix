{-# LANGUAGE FunctionalDependencies #-}

module Conflix.Api.Models.Internal.FromDbToModel (FromDbToModel (..)) where

class FromDbToModel db a | db -> a where
    toModel :: db -> a
