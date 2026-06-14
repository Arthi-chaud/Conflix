{-# LANGUAGE OverloadedStrings #-}

module Seed.Default (defaultRepo, DefaultRepo (..)) where

import qualified Conflix.Api.Db.Models as Db
import Seed.Db (Seed)
import Seed.Repo

newtype DefaultRepo = DefaultRepo {_repo :: Repo}

defaultRepo :: Seed DefaultRepo
defaultRepo pool = do
    i <- runS pool $ newImage Db.Avatar
    a <- runS pool $ newArtist "Madonna" (Just $ Db.imagePk i)
    return $ DefaultRepo $ Repo [a] [i]
