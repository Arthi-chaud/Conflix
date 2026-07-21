module Conflix.Scanner.Metadata (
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
    { artistName :: f T.Text
    , name :: f T.Text
    , releaseDate :: f UTCTime
    }

type PartialPackageMetadata = PackageMetadataF Maybe
type PackageMetadata = PackageMetadataF Identity

instance Semigroup PartialPackageMetadata where
    a <> b =
        PackageMetadataF
            { artistName = eitherField (.artistName) a b
            , name = eitherField (.name) a b
            , releaseDate = eitherField (.releaseDate) a b
            }

instance Monoid PartialPackageMetadata where
    mempty = PackageMetadataF Nothing Nothing Nothing

data MovieType = Concert | RealMovie | Documentary | OtherMovie

data MovieMetadataF f = MovieMetadataF
    { package :: PackageMetadataF f
    , name :: f T.Text
    , artistName :: f T.Text
    , type_ :: f MovieType
    , filePath :: f T.Text
    }

instance Semigroup PartialMovieMetadata where
    a <> b =
        MovieMetadataF
            { package = a.package <> b.package
            , name = eitherField (.name) a b
            , artistName = eitherField (.artistName) a b
            , type_ = eitherField (.type_) a b
            , filePath = eitherField (.filePath) a b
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
    { package :: PackageMetadataF f
    , name :: f T.Text
    , index :: f Int
    , artistName :: f T.Text
    , type_ :: f ExtraType
    , filePath :: f T.Text
    }

type PartialExtraMetadata = ExtraMetadataF Maybe
type ExtraMetadata = ExtraMetadataF Identity

instance Semigroup PartialExtraMetadata where
    a <> b =
        ExtraMetadataF
            { package = a.package <> b.package
            , name = eitherField (.name) a b
            , artistName = eitherField (.artistName) a b
            , type_ = eitherField (.type_) a b
            , filePath = eitherField (.filePath) a b
            , index = eitherField (.index) a b
            }

instance Monoid PartialExtraMetadata where
    mempty = ExtraMetadataF mempty Nothing Nothing Nothing Nothing Nothing

data ImageMetadataF f = ImageMetadataF
    { package :: PackageMetadataF f
    , filePath :: f T.Text
    , type_ :: f ImageType
    }

data ImageType = Banner | Poster | Thumbnail

type PartialImageMetadata = ImageMetadataF Maybe
type ImageMetadata = ImageMetadataF Identity

data AvatarMetadataF f = AvatarMetadataF
    { artistName :: f T.Text
    , filePath :: f T.Text
    }

type PartialAvatarMetadata = AvatarMetadataF Maybe
type AvatarMetadata = AvatarMetadataF Identity

instance Semigroup PartialImageMetadata where
    a <> b =
        ImageMetadataF
            { package = a.package <> b.package
            , filePath = eitherField (.filePath) a b
            , type_ = eitherField (.type_) a b
            }

instance Monoid PartialImageMetadata where
    mempty = ImageMetadataF mempty Nothing Nothing

data MetadataF f
    = Movie (MovieMetadataF f)
    | Extra (ExtraMetadataF f)
    | Image (ImageMetadataF f)

type PartialMetadata = MetadataF Maybe
type Metadata = MetadataF Identity

eitherField :: (Alternative f) => (a -> f b) -> a -> a -> f b
eitherField f a b = f a <|> f b

-- TODO: Conversion function (w/ error messages)
