{-# LANGUAGE OverloadedStrings #-}
{-# OPTIONS_GHC -Wno-missing-export-lists #-}

module Seed.Default where

import Conflix.Api.Db.Models (VideoQuality (P1080))
import qualified Conflix.Api.Db.Models as Db
import Lens.Micro ((^.))
import Rel8 (Result)
import Seed.Db (Seed)
import Seed.Repo

newtype DefaultRepo = DefaultRepo {toRepo :: Repo}

artist_ :: Int -> DefaultRepo -> Db.Artist Result
artist_ idx (DefaultRepo repo) = (repo ^. artists) !! idx

image_ :: Int -> DefaultRepo -> Db.Image Result
image_ idx (DefaultRepo repo) = (repo ^. images) !! idx

file_ :: Int -> DefaultRepo -> Db.File Result
file_ idx (DefaultRepo repo) = (repo ^. files) !! idx

-- | Does have an image
artist1 :: DefaultRepo -> Db.Artist Result
artist1 = artist_ 0

-- | Does not have an image
artist2 :: DefaultRepo -> Db.Artist Result
artist2 = artist_ 1

artist1Image :: DefaultRepo -> Db.Image Result
artist1Image = image_ 0

file1 :: DefaultRepo -> Db.File Result
file1 = file_ 0

defaultRepo :: Seed DefaultRepo
defaultRepo pool = do
    i <- runS pool $ newImage Db.Avatar
    a1 <- runS pool $ newArtist "Madonna" (Just $ Db.imagePk i)
    a2 <- runS pool $ newArtist "Peplab" Nothing
    f1 <- runS pool $ newFile "/a/b.mkv" P1080 300
    return $ DefaultRepo $ Repo [a1, a2] [i] [f1]
