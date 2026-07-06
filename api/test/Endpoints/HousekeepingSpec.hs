{-# LANGUAGE OverloadedStrings #-}

module Endpoints.HousekeepingSpec (spec) where

import qualified Conflix.Api.Db.Models as Db
import Data.Aeson
import Data.Functor (void)
import Data.UUID as UUID
import Lens.Micro
import Lens.Micro.Mtl
import Seed.Db
import Seed.Repo
import SetupApp
import Test.Hspec
import Test.Hspec.Wai (get, post)
import Utils

spec :: Spec
spec = do
    let runHousekeeping = void $ post "/housekeeping" mempty

    describe "Packages" $ do
        withApp
            ( \pool -> do
                a <- runS pool $ newArtist "A" Nothing
                p <- runS pool $ newPackage "P" Nothing a.pk Nothing Nothing
                return $ Repo [] [] [] [p] [] [] []
            )
            $ do
                it "deletes empty packages" $ do
                    pkg <- (!! 0) <$> view packages
                    runHousekeeping
                    res <- get $ "/packages/" <> UUID.toASCIIBytes pkg.uuid
                    statusShouldBe404 res
        describe "keeps packages with one" $ do
            let packageExists = do
                    pkg <- (!! 0) <$> view packages
                    runHousekeeping
                    res <- get $ "/packages/" <> UUID.toASCIIBytes pkg.uuid
                    statusShouldBe200 res
                    obj <- decodeJSONResObject res
                    obj .: "id" `shouldParse` pkg.uuid

            withApp
                ( \pool -> do
                    a <- runS pool $ newArtist "A" Nothing
                    p <- runS pool $ newPackage "P" Nothing a.pk Nothing Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    e <- runS pool $ newExtra "E" Db.MusicVideo 1 p.pk a.pk f.pk Nothing
                    return $ Repo [a] [] [] [p] [] [] [e]
                )
                $ do
                    it "extra" packageExists
            withApp
                ( \pool -> do
                    a <- runS pool $ newArtist "A" Nothing
                    p <- runS pool $ newPackage "P" Nothing a.pk Nothing Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    m <- runS pool $ newMovie "M" Db.Concert p.pk a.pk f.pk Nothing
                    return $ Repo [a] [] [] [p] [m] [] []
                )
                $ do
                    it "movie" packageExists

    describe "Images" $ do
        withApp
            ( \pool -> do
                i <- runS pool $ newImage Db.Thumbnail
                return $ (images <>~ [i]) emptyRepo
            )
            $ do
                it "deletes orphan image" $ do
                    img <- (!! 0) <$> view images
                    runHousekeeping
                    res <- get $ "/images/" <> UUID.toASCIIBytes img.uuid
                    statusShouldBe404 res

        describe "keeps image attached to" $ do
            let imageExists = do
                    img <- (!! 0) <$> view images
                    runHousekeeping
                    res <- get $ "/images/" <> UUID.toASCIIBytes img.uuid
                    statusShouldBe200 res
                    obj <- decodeJSONResObject res
                    obj .: "id" `shouldParse` img.uuid
            withApp
                ( \pool -> do
                    i <- runS pool $ newImage Db.Thumbnail
                    a <- runS pool $ newArtist "A" (Just i.pk)
                    p <- runS pool $ newPackage "P" Nothing a.pk Nothing Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    m <- runS pool $ newMovie "M" Db.Concert p.pk a.pk f.pk Nothing
                    return $ Repo [a] [i] [f] [p] [m] [] []
                )
                $ it "artist" imageExists
            withApp
                ( \pool -> do
                    i <- runS pool $ newImage Db.Thumbnail
                    a <- runS pool $ newArtist "A" Nothing
                    p <- runS pool $ newPackage "P" Nothing a.pk Nothing Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    m <- runS pool $ newMovie "M" Db.Concert p.pk a.pk f.pk (Just i.pk)
                    return $ Repo [a] [i] [f] [p] [m] [] []
                )
                $ it "movie" imageExists

            withApp
                ( \pool -> do
                    i <- runS pool $ newImage Db.Thumbnail
                    a <- runS pool $ newArtist "A" Nothing
                    p <- runS pool $ newPackage "P" Nothing a.pk (Just i.pk) Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    m <- runS pool $ newMovie "M" Db.Concert p.pk a.pk f.pk Nothing
                    return $ Repo [a] [i] [f] [p] [m] [] []
                )
                $ it "package (poster)" imageExists

            withApp
                ( \pool -> do
                    i <- runS pool $ newImage Db.Thumbnail
                    a <- runS pool $ newArtist "A" Nothing
                    p <- runS pool $ newPackage "P" Nothing a.pk Nothing (Just i.pk)
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    m <- runS pool $ newMovie "M" Db.Concert p.pk a.pk f.pk Nothing
                    return $ Repo [a] [i] [f] [p] [m] [] []
                )
                $ it "package (banner)" imageExists

            withApp
                ( \pool -> do
                    i <- runS pool $ newImage Db.Thumbnail
                    a <- runS pool $ newArtist "A" Nothing
                    p <- runS pool $ newPackage "P" Nothing a.pk Nothing Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    e <- runS pool $ newExtra "E" Db.MusicVideo 1 p.pk a.pk f.pk (Just i.pk)
                    return $ Repo [a] [i] [f] [p] [] [] [e]
                )
                $ it "extra" imageExists

            withApp
                ( \pool -> do
                    i <- runS pool $ newImage Db.Thumbnail
                    a <- runS pool $ newArtist "A" Nothing
                    p <- runS pool $ newPackage "P" Nothing a.pk Nothing Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    m <- runS pool $ newMovie "M" Db.Concert p.pk a.pk f.pk Nothing
                    c <- runS pool $ newChapter "C" m.pk 0 (Just i.pk)
                    return $ Repo [a] [i] [f] [p] [m] [c] []
                )
                $ it "chapter" imageExists
