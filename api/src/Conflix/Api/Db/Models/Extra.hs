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
    deriving stock (Eq, Show, Bounded, Prelude.Enum, Generic)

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
    { pk :: Column f Int64
    , uuid :: Column f UUID
    , name :: Column f Text
    , extraType :: Column f (Rel8.Enum ExtraType)
    , index :: Column f (Maybe Int16)
    , registeredAt :: Column f UTCTime
    , thumbnailPk :: Column f (Maybe Int64)
    , packagePk :: Column f Int64
    , artistPk :: Column f Int64
    , filePk :: Column f Int64
    }
    deriving stock (Generic)
    deriving anyclass (Rel8able)

extraSchema :: TableSchema (Extra Name)
extraSchema =
    TableSchema
        { name = QualifiedName "extras" Nothing
        , columns =
            Extra
                { pk = "pk"
                , uuid = "id"
                , name = "name"
                , extraType = "type"
                , index = "index"
                , registeredAt = "registered_at"
                , thumbnailPk = "thumbnail_pk"
                , packagePk = "package_pk"
                , artistPk = "artist_pk"
                , filePk = "file_pk"
                }
        }
