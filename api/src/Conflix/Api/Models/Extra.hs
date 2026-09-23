{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Extra (
    Extra (..),
    ExtraType (..),
    ExtraInclude (..),
    ExtraSortingKey (..),
    ExtraFilter (..),
) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Db.Models.Extra (ExtraType (..))
import Conflix.Api.Models.Artist
import Conflix.Api.Models.File
import Conflix.Api.Models.Image (Image)
import Conflix.Api.Models.Includeable (Includeable)
import Conflix.Api.Models.Internal.Enum
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.Package (Package)
import Data.Int
import qualified Data.OpenApi as OpenApi
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics
import qualified Rel8

data Extra = Extra
    { uuid :: UUID
    , name :: T.Text
    , extraType :: ExtraType
    , index :: Maybe Int16
    , registeredAt :: UTCTime
    , thumbnail :: Includeable (Maybe Image)
    , package :: Includeable Package
    , artist :: Includeable Artist
    , file :: Includeable File
    }
    deriving stock (Generic)

instance StrEnum ExtraType where
    toString = \case
        Trailer -> "trailer"
        Interview -> "interview"
        BehindTheScenes -> "behind_the_scenes"
        MusicVideo -> "music_video"
        AlternateView -> "alternate_view"
        Backdrops -> "backdrops"
        Performance -> "performance"
        OtherExtra -> "other"

$(deriveEnumSerialiser ''ExtraType)
$(deriveEnumParser ''ExtraType)
$(deriveRecordSerialiser ''Extra "extra")

data ExtraInclude = ExtraThumbnail | ExtraPackage | ExtraArtist | ExtraFile deriving stock (Eq, Ord, Bounded, Enum)
instance StrEnum ExtraInclude where
    toString = \case
        ExtraThumbnail -> "thumbnail"
        ExtraPackage -> "package"
        ExtraArtist -> "artist"
        ExtraFile -> "file"
$(deriveEnumParser ''ExtraInclude)

data ExtraSortingKey = ExtraName | ExtraAddDate | ExtraIndex deriving stock (Eq, Show, Bounded, Enum)
instance StrEnum ExtraSortingKey where
    toString = \case
        ExtraName -> "name"
        ExtraAddDate -> "add_date"
        ExtraIndex -> "index"
$(deriveEnumParser ''ExtraSortingKey)

data ExtraFilter = Filter {package :: Maybe UUID, artist :: Maybe UUID, extra_type :: Maybe ExtraType}
    deriving stock (Eq, Show, Generic)
instance OpenApi.ToSchema ExtraFilter

instance FromDbToModel (Db.Extra Db.Result, Includeable (Maybe Image), Includeable Package, Includeable Artist, Includeable File) Extra where
    toModel (extra, thumbnail, package, artist, file) = Extra{..}
      where
        Db.Extra{uuid, name, registeredAt, index} = extra
        Rel8.Enum extraType = extra.extraType
