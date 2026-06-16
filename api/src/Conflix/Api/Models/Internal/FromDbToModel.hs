{-# LANGUAGE FunctionalDependencies #-}

module Conflix.Api.Models.Internal.FromDbToModel (FromDbToModel (..), toModelF, toModelMaybe) where

class FromDbToModel db a | db -> a where
    toModel :: db -> a

toModelF :: (FromDbToModel db a, Functor f) => f b -> (b -> db) -> f a
toModelF fb f = fmap (toModel . f) fb

toModelMaybe :: (FromDbToModel db a) => Maybe db -> Maybe a
toModelMaybe = fmap toModel
