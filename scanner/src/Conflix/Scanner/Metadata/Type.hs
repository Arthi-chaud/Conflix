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
    --- * Complete
    Partial (..),

    -- * Either
    EitherVideoMetadataF,
    EitherImageMetadataF,
    EitherVideoMetadata,
    EitherImageMetadata,
    toEitherMetadata,
) where

import Control.Applicative (Alternative, (<|>))
import Control.Monad
import Data.Bifunctor
import Data.Functor.Identity
import qualified Data.Text as T
import Data.Time.Clock

class Partial a where
    complete :: (MonadFail m, Alternative m) => a Maybe -> m (a Identity)

{-# INLINE _fieldOrFail #-}
_fieldOrFail :: (MonadFail m) => Maybe a -> String -> m (Identity a)
_fieldOrFail field fieldName =
    maybe
        (fail $ "Missing field " ++ fieldName)
        (pure . Identity)
        field

data PackageMetadataF f = PackageMetadataF
    { _artistName :: f T.Text
    , _name :: f T.Text
    , _releaseDate :: f (Maybe UTCTime)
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

instance Partial PackageMetadataF where
    complete PackageMetadataF{..} =
        PackageMetadataF
            <$> _fieldOrFail _artistName "Package's Artist Name"
            <*> _fieldOrFail _name "Package's name"
            <*> pure (Identity $ join _releaseDate)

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

instance Partial MovieMetadataF where
    complete MovieMetadataF{..} = do
        package <- complete _package
        MovieMetadataF package
            <$> _fieldOrFail _name "Movie's Name"
            <*> (_fieldOrFail _artistName "Movie's Artist Name" <|> pure package._artistName)
            <*> maybe (pure $ Identity OtherMovie) (pure . Identity) _type_
            <*> _fieldOrFail _filePath "Movie's file path"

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
    , _index :: f (Maybe Int)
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

instance Partial ExtraMetadataF where
    complete ExtraMetadataF{..} = do
        package <- complete _package
        ExtraMetadataF package
            <$> _fieldOrFail _name "Extra's Name"
            <*> pure (Identity $ join _index)
            <*> pure (maybe package._artistName Identity _artistName)
            <*> maybe (pure $ Identity OtherExtra) (pure . Identity) _type_
            <*> _fieldOrFail _filePath "Extra's file path"

data ImageMetadataF f = ImageMetadataF
    { _package :: PackageMetadataF f
    , _filePath :: f T.Text
    , _type_ :: ImageType
    }

data ImageType = Banner | Poster | Thumbnail | ArtistAvatar

type PartialImageMetadata = ImageMetadataF Maybe
type ImageMetadata = ImageMetadataF Identity

instance Semigroup PartialImageMetadata where
    a <> b =
        ImageMetadataF
            { _package = a._package <> b._package
            , _filePath = eitherField (._filePath) a b
            , _type_ = a._type_
            }

instance Partial ImageMetadataF where
    complete ImageMetadataF{..} = do
        package <- complete _package
        ImageMetadataF package
            <$> _fieldOrFail _filePath "Image's file path"
            <*> pure _type_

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

instance Partial AvatarMetadataF where
    complete AvatarMetadataF{..} =
        AvatarMetadataF
            <$> _fieldOrFail _artistName "Avatar's artist name"
            <*> _fieldOrFail _filePath "Avatar's type path"

type PartialAvatarMetadata = AvatarMetadataF Maybe
type AvatarMetadata = AvatarMetadataF Identity

data MetadataF f
    = Movie (MovieMetadataF f)
    | Extra (ExtraMetadataF f)
    | Image (ImageMetadataF f)
    | Avatar (AvatarMetadataF f)

instance Partial MetadataF where
    complete = \case
        (Movie m) -> Movie <$> complete m
        (Extra e) -> Extra <$> complete e
        (Image i) -> Image <$> complete i
        (Avatar a) -> Avatar <$> complete a

type PartialMetadata = MetadataF Maybe
type Metadata = MetadataF Identity

type EitherVideoMetadataF f = Either (MovieMetadataF f) (ExtraMetadataF f)
type EitherVideoMetadata = EitherVideoMetadataF Identity

type EitherImageMetadataF f = Either (ImageMetadataF f) (AvatarMetadataF f)
type EitherImageMetadata = EitherImageMetadataF Identity

toEitherMetadata :: [MetadataF f] -> ([EitherImageMetadataF f], [EitherVideoMetadataF f])
toEitherMetadata =
    foldr
        ( \case
            Avatar m -> first (Right m :)
            Image m -> first (Left m :)
            Movie m -> second (Left m :)
            Extra m -> second (Right m :)
        )
        ([], [])

eitherField :: (Alternative f) => (a -> f b) -> a -> a -> f b
eitherField f a b = f a <|> f b
