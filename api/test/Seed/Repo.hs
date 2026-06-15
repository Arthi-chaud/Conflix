{-# LANGUAGE OverloadedStrings #-}

module Seed.Repo (Repo (..), artists, images, files, runS, newArtist, newImage, newFile) where

import Conflix.Api.Db.Models (VideoQuality)
import qualified Conflix.Api.Db.Models as Db
import Data.Int
import qualified Data.Text as T
import Lens.Micro.TH (makeLenses)
import Rel8
import Seed.Db

data Repo = Repo
    { _artists :: [Db.Artist Result]
    , _images :: [Db.Image Result]
    , _files :: [Db.File Result]
    }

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
                            unsafeDefault
                            unsafeDefault
                            (lit artistName)
                            unsafeDefault
                            (maybe Rel8.null (Rel8.nullify . Rel8.lit) imagePk)
                        ]
                , onConflict = Abort
                , returning = Returning id
                }

newFile :: T.Text -> VideoQuality -> Int64 -> S (Db.File Result)
newFile path quality duration = do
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
                            (lit $ Enum quality)
                            (lit duration)
                            unsafeDefault
                        ]
                , onConflict = Abort
                , returning = Returning id
                }
