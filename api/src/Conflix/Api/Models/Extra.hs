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
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.Package (Package)
import Data.Int
import Data.Swagger (ToSchema)
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics
import qualified Rel8

data Extra = Extra
    { extraId :: UUID
    , extraName :: T.Text
    , extraType :: ExtraType
    , extraIndex :: Int16
    , extraRegisteredAt :: UTCTime
    , extraThumbnail :: Includeable (Maybe Image)
    , extraPackage :: Includeable Package
    , extraArtist :: Includeable Artist
    , extraFile :: Includeable File
    }
    deriving (Generic)

$(deriveToJSONAndSchemaForEnum ''ExtraType)
$( deriveFromHttpApiDataAndParamSchemaForEnum
    ''ExtraType
    [ "trailer"
    , "interview"
    , "behind_the_scenes"
    , "music_video"
    , "alternate_view"
    , "backdrops"
    , "performance"
    , "other"
    ]
 )
$(deriveToJSONAndSchemaForRecord ''Extra "extra")

data ExtraInclude = ExtraThumbnail | ExtraPackage | ExtraArtist | ExtraFile deriving (Eq, Ord)
$(deriveFromHttpApiDataAndParamSchemaForEnum ''ExtraInclude ["thumbnail", "package", "artist", "file"])

data ExtraSortingKey = ExtraName | ExtraAddDate | ExtraIndex deriving (Eq, Show)
$(deriveFromHttpApiDataAndParamSchemaForEnum ''ExtraSortingKey ["name", "add_date", "index"])

data ExtraFilter = Filter {package :: Maybe UUID, artist :: Maybe UUID, extra_type :: Maybe ExtraType} deriving (Eq, Show, Generic, ToSchema)

instance FromDbToModel (Db.Extra Db.Result, Includeable (Maybe Image), Includeable Package, Includeable Artist, Includeable File) Extra where
    toModel (extra, extraThumbnail, extraPackage, extraArtist, extraFile) = Extra{..}
      where
        Db.Extra{extraId, extraName, extraRegisteredAt, extraIndex} = extra
        Rel8.Enum extraType = Db.extraType extra
