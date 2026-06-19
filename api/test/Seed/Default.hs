{-# LANGUAGE OverloadedStrings #-}
{-# OPTIONS_GHC -Wno-missing-export-lists #-}

module Seed.Default where

import qualified Conflix.Api.Db.Models as Db
import Data.Time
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

package_ :: Int -> DefaultRepo -> Db.Package Result
package_ idx (DefaultRepo repo) = (repo ^. packages) !! idx

movie_ :: Int -> DefaultRepo -> Db.Movie Result
movie_ idx (DefaultRepo repo) = (repo ^. movies) !! idx

chapter_ :: Int -> DefaultRepo -> Db.Chapter Result
chapter_ idx (DefaultRepo repo) = (repo ^. chapters) !! idx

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

artist1Package1 :: DefaultRepo -> Db.Package Result
artist1Package1 = package_ 0

artist2Package1 :: DefaultRepo -> Db.Package Result
artist2Package1 = package_ 1

artist1Package1Poster :: DefaultRepo -> Db.Image Result
artist1Package1Poster = image_ 1

artist1Package1Banner :: DefaultRepo -> Db.Image Result
artist1Package1Banner = image_ 2

artist2Package1Poster :: DefaultRepo -> Db.Image Result
artist2Package1Poster = image_ 3

artist1Movie1 :: DefaultRepo -> Db.Movie Result
artist1Movie1 = movie_ 0

artist2Movie1 :: DefaultRepo -> Db.Movie Result
artist2Movie1 = movie_ 1

artist1Movie1Chapter1 :: DefaultRepo -> Db.Chapter Result
artist1Movie1Chapter1 = chapter_ 0

artist1Movie1Chapter1Thumbnail :: DefaultRepo -> Db.Image Result
artist1Movie1Chapter1Thumbnail = image_ 4

artist1Movie1Chapter2 :: DefaultRepo -> Db.Chapter Result
artist1Movie1Chapter2 = chapter_ 1

artist2Movie1Chapter1 :: DefaultRepo -> Db.Chapter Result
artist2Movie1Chapter1 = chapter_ 2

artist2Movie1Chapter1Thumbnail :: DefaultRepo -> Db.Image Result
artist2Movie1Chapter1Thumbnail = image_ 5

defaultRepo :: Seed DefaultRepo
defaultRepo pool = do
    i <- runS pool $ newImage Db.Avatar
    i1 <- runS pool $ newImage Db.Poster
    i2 <- runS pool $ newImage Db.Banner
    i3 <- runS pool $ newImage Db.Poster
    i4 <- runS pool $ newImage Db.Thumbnail
    i5 <- runS pool $ newImage Db.Thumbnail
    a1 <- runS pool $ newArtist "Madonna" (Just $ Db.imagePk i)
    a2 <- runS pool $ newArtist "Pink" Nothing
    f1 <- runS pool $ newFile "/a/b.mkv" Db.P576 300
    f2 <- runS pool $ newFile "/a/c.mkv" Db.P480 300
    p1 <-
        runS pool $
            newPackage
                "The Confessions Tour"
                (Just $ mkDate "2007-01-26")
                (Db.artistPk a1)
                (Just $ Db.imagePk i1)
                (Just $ Db.imagePk i2)

    m1 <-
        runS pool $
            newMovie
                "The Confessions Tour"
                Db.Concert
                (Db.packagePk p1)
                (Db.artistPk a1)
                (Db.filePk f1)
                Nothing
    ch1 <- runS pool $ newChapter "Future Lovers" (Db.moviePk m1) 0 (Just $ Db.imagePk i4)
    ch2 <- runS pool $ newChapter "Get Together" (Db.moviePk m1) 2 Nothing
    p2 <-
        runS pool $
            newPackage
                "Live in Europe"
                (Just $ mkDate "2007-01-01")
                (Db.artistPk a2)
                (Just $ Db.imagePk i3)
                Nothing

    m2 <-
        runS pool $
            newMovie
                "Live in Europe"
                Db.Concert
                (Db.packagePk p1)
                (Db.artistPk a2)
                (Db.filePk f2)
                Nothing
    ch3 <- runS pool $ newChapter "Can't Take Me Home" (Db.moviePk m2) 0 (Just $ Db.imagePk i5)
    return $ DefaultRepo $ Repo [a1, a2] [i, i1, i2, i3, i4, i5] [f1] [p1, p2] [m1, m2] [ch1, ch2, ch3]
  where
    mkDate = parseTimeOrError False defaultTimeLocale "%Y-%m-%d"
