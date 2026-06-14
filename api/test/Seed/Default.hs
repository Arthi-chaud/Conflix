{-# LANGUAGE OverloadedStrings #-}
{-# OPTIONS_GHC -Wno-missing-export-lists #-}

module Seed.Default where

import qualified Conflix.Api.Db.Models as Db
import Lens.Micro ((^.))
import Rel8 (Result)
import Seed.Db (Seed)
import Seed.Repo

newtype DefaultRepo = DefaultRepo Repo

artist1 :: DefaultRepo -> Db.Artist Result
artist1 (DefaultRepo repo) = (repo ^. artists) !! 0

artist1Image :: DefaultRepo -> Db.Image Result
artist1Image (DefaultRepo repo) = (repo ^. images) !! 0

defaultRepo :: Seed DefaultRepo
defaultRepo pool = do
    i <- runS pool $ newImage Db.Avatar
    a <- runS pool $ newArtist "Madonna" (Just $ Db.imagePk i)
    return $ DefaultRepo $ Repo [a] [i]
