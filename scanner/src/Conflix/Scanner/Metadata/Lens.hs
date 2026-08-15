{-# LANGUAGE FunctionalDependencies #-}
{-# OPTIONS_GHC -Wno-missing-export-lists #-}

module Conflix.Scanner.Metadata.Lens where

import Conflix.Scanner.Metadata.TH (makeMetadataLens)
import Conflix.Scanner.Metadata.Type
import qualified Data.Text as T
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

instance HasFilePath (MetadataF f) (f T.Text) where
    filePath = lens getter setter
      where
        getter = \case
            Image i -> i._filePath
            Movie m -> m._filePath
            Extra e -> e._filePath
            Avatar a -> a._filePath
        setter s fp = case s of
            Avatar a -> Avatar (a & filePath .~ fp)
            Image i -> Image (i & filePath .~ fp)
            Movie m -> Movie (m & filePath .~ fp)
            Extra e -> Extra (e & filePath .~ fp)

package' :: Traversal' (MetadataF f) (PackageMetadataF f)
package' f = \case
    Movie m -> Movie <$> package f m
    Extra e -> Extra <$> package f e
    Image i -> Image <$> package f i
    other@(Avatar _) -> pure other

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
