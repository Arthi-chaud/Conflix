{-# LANGUAGE OverloadedStrings #-}

module Seed.Repo (
    Repo (..),
    emptyRepo,
    artists,
    images,
    files,
    movies,
    extras,
    packages,
    chapters,
    runS,
    newArtist,
    newImage,
    newFile,
    newPackage,
    newMovie,
    newChapter,
    newExtra,
) where

import Conflix.Api.Db.Models (VideoQuality)
import qualified Conflix.Api.Db.Models as Db
import qualified Conflix.Api.Models.Extra as Model
import qualified Conflix.Api.Models.Movie as Model
import Data.Int
import qualified Data.Text as T
import Lens.Micro.TH (makeLenses)
import Log (UTCTime)
import Rel8
import Seed.Db

data Repo = Repo
    { _artists :: [Db.Artist Result]
    , _images :: [Db.Image Result]
    , _files :: [Db.File Result]
    , _packages :: [Db.Package Result]
    , _movies :: [Db.Movie Result]
    , _chapters :: [Db.Chapter Result]
    , _extras :: [Db.Extra Result]
    }

emptyRepo :: Repo
emptyRepo = Repo [] [] [] [] [] [] []

makeLenses ''Repo

newImage :: Db.ImageType -> S (Db.Image Result)
newImage imageType = do
    run1 $
        insert $
            Insert
                { into = Db.imageSchema
                , rows =
                    values
                        [ Db.Image
                            unsafeDefault
                            unsafeDefault
                            (lit $ Enum imageType)
                            (nullify $ lit "AAAAAA")
                            (nullify $ lit 1)
                            (nullify $ lit [0xffffff])
                            Rel8.null
                        ]
                , onConflict = Abort
                , returning = Returning id
                }

newArtist :: T.Text -> Maybe Int64 -> S (Db.Artist Result)
newArtist artistName imagePk = do
    run1 $
        insert $
            Insert
                { into = Db.artistSchema
                , rows =
                    values
                        [ Db.Artist
                            { uuid = unsafeDefault
                            , pk = unsafeDefault
                            , name = lit artistName
                            , registeredAt = unsafeDefault
                            , imagePk = maybe Rel8.null (Rel8.nullify . Rel8.lit) imagePk
                            }
                        ]
                , onConflict = Abort
                , returning = Returning id
                }

newFile :: T.Text -> Maybe VideoQuality -> Maybe Int64 -> S (Db.File Result)
newFile path mquality mduration = do
    run1 $
        insert $
            Insert
                { into = Db.fileSchema
                , rows =
                    values
                        [ Db.File
                            unsafeDefault
                            unsafeDefault
                            (lit path)
                            (maybe Rel8.null (Rel8.nullify . Rel8.lit . Enum) mquality)
                            (maybe Rel8.null (Rel8.nullify . Rel8.lit) mduration)
                            unsafeDefault
                        ]
                , onConflict = Abort
                , returning = Returning id
                }

newPackage :: T.Text -> Maybe UTCTime -> Int64 -> Maybe Int64 -> Maybe Int64 -> S (Db.Package Result)
newPackage packageName date artistId posterId bannerId = do
    run1 $
        insert $
            Insert
                { into = Db.packageSchema
                , rows =
                    values
                        [ Db.Package
                            unsafeDefault
                            unsafeDefault
                            (lit packageName)
                            unsafeDefault
                            (lit date)
                            (lit artistId)
                            (maybe Rel8.null (Rel8.nullify . Rel8.lit) posterId)
                            (maybe Rel8.null (Rel8.nullify . Rel8.lit) bannerId)
                            Rel8.null
                            Rel8.null
                        ]
                , onConflict = Abort
                , returning = Returning id
                }

newMovie :: T.Text -> Model.MovieType -> Int64 -> Int64 -> Int64 -> Maybe Int64 -> S (Db.Movie Result)
newMovie movieName movieType packageId artistId fileId thumbnailId = do
    run1 $
        insert $
            Insert
                { into = Db.movieSchema
                , rows =
                    values
                        [ Db.Movie
                            unsafeDefault
                            unsafeDefault
                            (lit movieName)
                            (lit $ Enum movieType)
                            unsafeDefault
                            (maybe Rel8.null (Rel8.nullify . Rel8.lit) thumbnailId)
                            (lit packageId)
                            (lit artistId)
                            (lit fileId)
                        ]
                , onConflict = Abort
                , returning = Returning id
                }

newExtra :: T.Text -> Model.ExtraType -> Int16 -> Int64 -> Int64 -> Int64 -> Maybe Int64 -> S (Db.Extra Result)
newExtra movieName movieType index packageId artistId fileId thumbnailId = do
    run1 $
        insert $
            Insert
                { into = Db.extraSchema
                , rows =
                    values
                        [ Db.Extra
                            unsafeDefault
                            unsafeDefault
                            (lit movieName)
                            (lit $ Enum movieType)
                            (Rel8.nullify $ lit index)
                            unsafeDefault
                            (maybe Rel8.null (Rel8.nullify . Rel8.lit) thumbnailId)
                            (lit packageId)
                            (lit artistId)
                            (lit fileId)
                        ]
                , onConflict = Abort
                , returning = Returning id
                }

newChapter :: T.Text -> Int64 -> Int64 -> Maybe Int64 -> S (Db.Chapter Result)
newChapter chapterName movieId startTime thumbnailId = do
    run1 $
        insert $
            Insert
                { into = Db.chapterSchema
                , rows =
                    values
                        [ Db.Chapter
                            unsafeDefault
                            unsafeDefault
                            (lit chapterName)
                            (maybe Rel8.null (Rel8.nullify . Rel8.lit) thumbnailId)
                            (lit startTime)
                            (lit $ startTime + 1)
                            (lit movieId)
                        ]
                , onConflict = Abort
                , returning = Returning id
                }
