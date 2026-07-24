{-# LANGUAGE FunctionalDependencies #-}
{-# OPTIONS_GHC -Wno-missing-export-lists #-}

module Conflix.Scanner.Metadata.Lens where

import Conflix.Scanner.Metadata.TH (makeMetadataLens)
import Conflix.Scanner.Metadata.Type
import Lens.Micro

makeMetadataLens ''PackageMetadataF
makeMetadataLens ''MovieMetadataF
makeMetadataLens ''ExtraMetadataF
makeMetadataLens ''ImageMetadataF
makeMetadataLens ''AvatarMetadataF

instance (Monoid (PackageMetadataF f)) => HasPackage (MetadataF f) (PackageMetadataF f) where
    package = lens getter setter
      where
        getter = \case
            Image i -> i._package
            Movie m -> m._package
            Extra e -> e._package
            Avatar _ -> mempty
        setter s p = case s of
            Avatar _ -> s
            Image i -> Image (i & package .~ p)
            Movie m -> Movie (m & package .~ p)
            Extra e -> Extra (e & package .~ p)

movie :: Traversal' (MetadataF f) (MovieMetadataF f)
movie f = \case
    Movie m -> Movie <$> f m
    other -> pure other

extra :: Traversal' (MetadataF f) (ExtraMetadataF f)
extra f = \case
    Extra e -> Extra <$> f e
    other -> pure other

image :: Traversal' (MetadataF f) (ImageMetadataF f)
image f = \case
    Image e -> Image <$> f e
    other -> pure other

avatar :: Traversal' (MetadataF f) (AvatarMetadataF f)
avatar f = \case
    Avatar e -> Avatar <$> f e
    other -> pure other
