module Conflix.Scanner.Metadata.Type (
    -- * Metadata
    MetadataF (..),
    PartialMetadata,
    Metadata,
    --- * Package
    PackageMetadataF (..),
    PartialPackageMetadata,
    PackageMetadata,
    --- * Movie
    MovieMetadataF (..),
    MovieType (..),
    PartialMovieMetadata,
    MovieMetadata,
    --- * Extra
    ExtraMetadataF (..),
    ExtraType (..),
    PartialExtraMetadata,
    ExtraMetadata,
    --- * Image
    ImageMetadataF (..),
    ImageType (..),
    PartialImageMetadata,
    ImageMetadata,
    --- * Avatar
    AvatarMetadataF (..),
    PartialAvatarMetadata,
    AvatarMetadata,
) where

import Control.Applicative (Alternative, (<|>))
import Data.Functor.Identity (Identity)
import qualified Data.Text as T
import Data.Time.Clock

data PackageMetadataF f = PackageMetadataF
    { _artistName :: f T.Text
    , _name :: f T.Text
    , _releaseDate :: f UTCTime
    }

type PartialPackageMetadata = PackageMetadataF Maybe
type PackageMetadata = PackageMetadataF Identity

instance Semigroup PartialPackageMetadata where
    a <> b =
        PackageMetadataF
            { _artistName = eitherField (._artistName) a b
            , _name = eitherField (._name) a b
            , _releaseDate = eitherField (._releaseDate) a b
            }

instance Monoid PartialPackageMetadata where
    mempty = PackageMetadataF Nothing Nothing Nothing

data MovieType = Concert | RealMovie | Documentary | OtherMovie

data MovieMetadataF f = MovieMetadataF
    { _package :: PackageMetadataF f
    , _name :: f T.Text
    , _artistName :: f T.Text
    , _type_ :: f MovieType
    , _filePath :: f T.Text
    }

instance Semigroup PartialMovieMetadata where
    a <> b =
        MovieMetadataF
            { _package = a._package <> b._package
            , _name = eitherField (._name) a b
            , _artistName = eitherField (._artistName) a b
            , _type_ = eitherField (._type_) a b
            , _filePath = eitherField (._filePath) a b
            }

instance Monoid PartialMovieMetadata where
    mempty = MovieMetadataF mempty Nothing Nothing Nothing Nothing

type PartialMovieMetadata = MovieMetadataF Maybe
type MovieMetadata = MovieMetadataF Identity

data ExtraType
    = Trailer
    | Interview
    | BehindTheScenes
    | MusicVideo
    | AlternateView
    | Backdrops
    | Performance
    | OtherExtra

data ExtraMetadataF f = ExtraMetadataF
    { _package :: PackageMetadataF f
    , _name :: f T.Text
    , _index :: f Int
    , _artistName :: f T.Text
    , _type_ :: f ExtraType
    , _filePath :: f T.Text
    }

type PartialExtraMetadata = ExtraMetadataF Maybe
type ExtraMetadata = ExtraMetadataF Identity

instance Semigroup PartialExtraMetadata where
    a <> b =
        ExtraMetadataF
            { _package = a._package <> b._package
            , _name = eitherField (._name) a b
            , _artistName = eitherField (._artistName) a b
            , _type_ = eitherField (._type_) a b
            , _filePath = eitherField (._filePath) a b
            , _index = eitherField (._index) a b
            }

instance Monoid PartialExtraMetadata where
    mempty = ExtraMetadataF mempty Nothing Nothing Nothing Nothing Nothing

data ImageMetadataF f = ImageMetadataF
    { _package :: PackageMetadataF f
    , _filePath :: f T.Text
    , _type_ :: ImageType
    }

data ImageType = Banner | Poster | Thumbnail

type PartialImageMetadata = ImageMetadataF Maybe
type ImageMetadata = ImageMetadataF Identity

instance Semigroup PartialImageMetadata where
    a <> b =
        ImageMetadataF
            { _package = a._package <> b._package
            , _filePath = eitherField (._filePath) a b
            , _type_ = a._type_
            }

data AvatarMetadataF f = AvatarMetadataF
    { _artistName :: f T.Text
    , _filePath :: f T.Text
    }

instance Semigroup PartialAvatarMetadata where
    a <> b =
        AvatarMetadataF
            { _artistName = eitherField (._artistName) a b
            , _filePath = eitherField (._filePath) a b
            }

instance Monoid PartialAvatarMetadata where
    mempty = AvatarMetadataF Nothing Nothing

type PartialAvatarMetadata = AvatarMetadataF Maybe
type AvatarMetadata = AvatarMetadataF Identity

data MetadataF f
    = Movie (MovieMetadataF f)
    | Extra (ExtraMetadataF f)
    | Image (ImageMetadataF f)
    | Avatar (AvatarMetadataF f)

type PartialMetadata = MetadataF Maybe
type Metadata = MetadataF Identity

eitherField :: (Alternative f) => (a -> f b) -> a -> a -> f b
eitherField f a b = f a <|> f b
