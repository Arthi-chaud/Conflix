{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Package (Package (..), PackageSortingKey (..), PackageInclude (..), PackageFilter (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Artist
import Conflix.Api.Models.Image
import Conflix.Api.Models.Includeable
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Data.Swagger
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics (Generic)

data Package = Package
    { packageId :: UUID
    , packageName :: T.Text
    , packageRegisteredAt :: UTCTime
    , packageReleaseDate :: Maybe UTCTime
    , packageArtist :: Includeable Artist
    , packagePoster :: Includeable (Maybe Image)
    , packageBanner :: Includeable (Maybe Image)
    }
    deriving stock (Generic)

$(deriveToJSONAndSchemaForRecord ''Package "package")

data PackageInclude = PackageArtist | PackagePoster | PackageBanner deriving (Eq, Ord)
$(deriveFromHttpApiDataAndParamSchemaForEnum ''PackageInclude ["artist", "poster", "banner"])

data PackageSortingKey = PackageName | PackageReleaseDate | PackageAddDate deriving (Eq, Show)
$(deriveFromHttpApiDataAndParamSchemaForEnum ''PackageSortingKey ["name", "release_date", "add_date"])

newtype PackageFilter = Filter {artist :: Maybe UUID} deriving (Eq, Show, Generic, ToSchema)

instance FromDbToModel (Db.Package Db.Result, Includeable (Maybe Image), Includeable (Maybe Image), Includeable Artist) Package where
    toModel (Db.Package{..}, packagePoster, packageBanner, packageArtist) = Package{..}

instance FromDbToModel (Db.Package Db.Result) Package where
    toModel Db.Package{..} = Package{..}
      where
        packageArtist = NotIncluded
        packagePoster = NotIncluded
        packageBanner = NotIncluded
