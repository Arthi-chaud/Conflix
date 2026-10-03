{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Package (
    Package (..),
    PackageMetadata (..),
    PackageSortingKey (..),
    PackageInclude (..),
    PackageFilter (..),
    UpdatePackage (..),
    PackageMetadataDto (..),
) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Artist
import Conflix.Api.Models.Image
import Conflix.Api.Models.Includeable
import Conflix.Api.Models.Internal.Enum
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Data.Int
import Data.Maybe
import qualified Data.OpenApi as OpenApi
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics (Generic)

data Package = Package
    { uuid :: UUID
    , name :: T.Text
    , registeredAt :: UTCTime
    , releaseDate :: Maybe UTCTime
    , artist :: Includeable Artist
    , poster :: Includeable (Maybe Image)
    , banner :: Includeable (Maybe Image)
    , logo :: Includeable (Maybe Image)
    , backdrop :: Includeable (Maybe Image)
    , metadata :: Includeable PackageMetadata
    }
    deriving stock (Generic)

data PackageMetadata = PackageMetadata
    { description :: Maybe T.Text
    , tagline :: Maybe T.Text
    , rating :: Maybe Int16
    -- ^ A number between 0 and 100
    , tmdbId :: Maybe Int64
    }
    deriving stock (Show, Generic)

$(deriveRecordSerialiser ''PackageMetadata "")
$(deriveRecordSerialiser ''Package "package")

data PackageInclude
    = PackageArtist
    | PackagePoster
    | PackageLogo
    | PackageBanner
    | PackageBackdrop
    | PackageExternalMetadata
    deriving stock (Eq, Ord, Bounded, Enum)
instance StrEnum PackageInclude where
    toString = \case
        PackageArtist -> "artist"
        PackagePoster -> "poster"
        PackageBanner -> "banner"
        PackageLogo -> "logo"
        PackageBackdrop -> "backdrop"
        PackageExternalMetadata -> "metadata"
$(deriveEnumParser ''PackageInclude)

data PackageSortingKey
    = PackageName
    | PackageReleaseDate
    | PackageAddDate
    deriving stock (Eq, Show, Bounded, Enum)
instance StrEnum PackageSortingKey where
    toString = \case
        PackageName -> "name"
        PackageReleaseDate -> "release_date"
        PackageAddDate -> "add_date"
$(deriveEnumParser ''PackageSortingKey)

data PackageFilter = Filter
    { artist :: Maybe UUID
    , name :: Maybe T.Text
    }
    deriving stock (Eq, Show, Generic)
instance OpenApi.ToSchema PackageFilter

newtype UpdatePackage = UpdatePackage
    { releaseDate :: Maybe UTCTime
    }
    deriving stock (Generic)

$(deriveRecordParser ''UpdatePackage "")

instance
    FromDbToModel
        ( Db.Package Db.Result
        , Includeable (Maybe Image)
        , Includeable (Maybe Image)
        , Includeable (Maybe Image)
        , Includeable (Maybe Image)
        , Includeable Artist
        , Includeable (Maybe PackageMetadata)
        )
        Package
    where
    toModel (Db.Package{..}, poster, banner, logo, backdrop, artist, mmetadata) = Package{..}
      where
        metadata =
            Data.Maybe.fromMaybe
                ( PackageMetadata
                    { description = Nothing
                    , tagline = Nothing
                    , rating = Nothing
                    , tmdbId = Nothing
                    }
                )
                <$> mmetadata

instance FromDbToModel (Db.Package Db.Result) Package where
    toModel Db.Package{..} = Package{..}
      where
        artist = NotIncluded
        metadata = NotIncluded
        poster = NotIncluded
        banner = NotIncluded
        logo = NotIncluded
        backdrop = NotIncluded

instance FromDbToModel (Db.PackageMetadata Db.Result) PackageMetadata where
    toModel Db.PackageMetadata{..} = PackageMetadata{..}

data PackageMetadataDto = PackageMetadataDto
    { description :: Maybe T.Text
    , tagline :: Maybe T.Text
    , rating :: Maybe Int16
    -- ^ A number between 0 and 100
    , tmdbId :: Maybe Int64
    }
    deriving stock (Show, Generic)

$(deriveRecordParser ''PackageMetadataDto "")
