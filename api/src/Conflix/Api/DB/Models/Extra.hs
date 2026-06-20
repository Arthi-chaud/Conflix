{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Db.Models.Extra (ExtraType (..), Extra (..), extraSchema) where

import Conflix.Api.Db.Models.Internal.TH (makeDBEnum)
import Data.Int
import Data.Text
import Data.Time
import Data.UUID
import GHC.Generics
import Rel8

data ExtraType
    = Trailer
    | Interview
    | BehindTheScenes
    | MusicVideo
    | AlternateView
    | Backdrops
    | Performance
    | OtherExtra
    deriving (Eq, Show, Generic)

makeDBEnum
    ''ExtraType
    "extra_type"
    [ "trailer"
    , "interview"
    , "behind_the_scenes"
    , "music_video"
    , "alternate_view"
    , "backdrops"
    , "performance"
    , "other"
    ]

data Extra f = Extra
    { extraPk :: Column f Int64
    , extraId :: Column f UUID
    , extraName :: Column f Text
    , extraType :: Column f (Rel8.Enum ExtraType)
    , extraIndex :: Column f Int16
    , extraRegisteredAt :: Column f UTCTime
    , extraThumbnailPk :: Column f (Maybe Int64)
    , extraPackagePk :: Column f Int64
    , extraArtistPk :: Column f Int64
    , extraFilePk :: Column f Int64
    }
    deriving stock (Generic)
    deriving anyclass (Rel8able)

extraSchema :: TableSchema (Extra Name)
extraSchema =
    TableSchema
        { name = QualifiedName "extras" Nothing
        , columns =
            Extra
                { extraPk = "pk"
                , extraId = "id"
                , extraName = "name"
                , extraType = "type"
                , extraIndex = "index"
                , extraRegisteredAt = "registered_at"
                , extraThumbnailPk = "thumbnail_pk"
                , extraPackagePk = "package_pk"
                , extraArtistPk = "artist_pk"
                , extraFilePk = "file_pk"
                }
        }
