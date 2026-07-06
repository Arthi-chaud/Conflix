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

    describe "Artists" $ do
        let artistShouldExist shouldExist = do
                artist <- (!! 0) <$> view artists
                runHousekeeping
                res <- get $ "/artists/" <> UUID.toASCIIBytes artist.uuid
                if shouldExist
                    then do
                        statusShouldBe200 res
                        obj <- decodeJSONResObject res
                        obj .: "id" `shouldParse` artist.uuid
                    else statusShouldBe404 res
        withApp
            ( \pool -> do
                a <- runS pool $ newArtist "A" Nothing
                return $ Repo [a] [] [] [] [] [] []
            )
            $ do
                it "deletes artists without relations" $ artistShouldExist False

        describe "keeps artist with one" $ do
            withApp
                ( \pool -> do
                    a <- runS pool $ newArtist "A" Nothing
                    a1 <- runS pool $ newArtist "B" Nothing
                    p <- runS pool $ newPackage "P" Nothing a1.pk Nothing Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    e <- runS pool $ newExtra "E" Db.MusicVideo 1 p.pk a.pk f.pk Nothing
                    return $ Repo [a] [] [] [p] [] [] [e]
                )
                $ do
                    it "extra" $ artistShouldExist True

            withApp
                ( \pool -> do
                    a <- runS pool $ newArtist "A" Nothing
                    a1 <- runS pool $ newArtist "B" Nothing
                    p <- runS pool $ newPackage "P" Nothing a1.pk Nothing Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    m <- runS pool $ newMovie "M" Db.Concert p.pk a.pk f.pk Nothing
                    return $ Repo [a] [] [] [p] [m] [] []
                )
                $ do
                    it "movie" $ artistShouldExist True

            withApp
                ( \pool -> do
                    a <- runS pool $ newArtist "A" Nothing
                    a1 <- runS pool $ newArtist "B" Nothing
                    p <- runS pool $ newPackage "P" Nothing a.pk Nothing Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    m <- runS pool $ newMovie "M" Db.Concert p.pk a1.pk f.pk Nothing
                    return $ Repo [a] [] [] [p] [m] [] []
                )
                $ do
                    it "package" $ artistShouldExist True

    describe "Packages" $ do
        let packageShouldExist shouldExist = do
                pkg <- (!! 0) <$> view packages
                runHousekeeping
                res <- get $ "/packages/" <> UUID.toASCIIBytes pkg.uuid
                if shouldExist
                    then do
                        statusShouldBe200 res
                        obj <- decodeJSONResObject res
                        obj .: "id" `shouldParse` pkg.uuid
                    else statusShouldBe404 res
        withApp
            ( \pool -> do
                a <- runS pool $ newArtist "A" Nothing
                p <- runS pool $ newPackage "P" Nothing a.pk Nothing Nothing
                return $ Repo [] [] [] [p] [] [] []
            )
            $ do
                it "deletes empty packages" $ packageShouldExist False
        describe "keeps packages with one" $ do
            withApp
                ( \pool -> do
                    a <- runS pool $ newArtist "A" Nothing
                    p <- runS pool $ newPackage "P" Nothing a.pk Nothing Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    e <- runS pool $ newExtra "E" Db.MusicVideo 1 p.pk a.pk f.pk Nothing
                    return $ Repo [a] [] [] [p] [] [] [e]
                )
                $ do
                    it "extra" $ packageShouldExist True
            withApp
                ( \pool -> do
                    a <- runS pool $ newArtist "A" Nothing
                    p <- runS pool $ newPackage "P" Nothing a.pk Nothing Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    m <- runS pool $ newMovie "M" Db.Concert p.pk a.pk f.pk Nothing
                    return $ Repo [a] [] [] [p] [m] [] []
                )
                $ do
                    it "movie" $ packageShouldExist True

    describe "Images" $ do
        let imageShouldExist shouldExist = do
                img <- (!! 0) <$> view images
                runHousekeeping
                res <- get $ "/images/" <> UUID.toASCIIBytes img.uuid
                if shouldExist
                    then do
                        statusShouldBe200 res
                        obj <- decodeJSONResObject res
                        obj .: "id" `shouldParse` img.uuid
                    else statusShouldBe404 res
        withApp
            ( \pool -> do
                i <- runS pool $ newImage Db.Thumbnail
                return $ (images <>~ [i]) emptyRepo
            )
            $ do
                it "deletes orphan image" $ imageShouldExist False
        describe "keeps image attached to" $ do
            withApp
                ( \pool -> do
                    i <- runS pool $ newImage Db.Thumbnail
                    a <- runS pool $ newArtist "A" (Just i.pk)
                    p <- runS pool $ newPackage "P" Nothing a.pk Nothing Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    m <- runS pool $ newMovie "M" Db.Concert p.pk a.pk f.pk Nothing
                    return $ Repo [a] [i] [f] [p] [m] [] []
                )
                $ it "artist"
                $ imageShouldExist True

            withApp
                ( \pool -> do
                    i <- runS pool $ newImage Db.Thumbnail
                    a <- runS pool $ newArtist "A" Nothing
                    p <- runS pool $ newPackage "P" Nothing a.pk Nothing Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    m <- runS pool $ newMovie "M" Db.Concert p.pk a.pk f.pk (Just i.pk)
                    return $ Repo [a] [i] [f] [p] [m] [] []
                )
                $ it "movie"
                $ imageShouldExist True

            withApp
                ( \pool -> do
                    i <- runS pool $ newImage Db.Thumbnail
                    a <- runS pool $ newArtist "A" Nothing
                    p <- runS pool $ newPackage "P" Nothing a.pk (Just i.pk) Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    m <- runS pool $ newMovie "M" Db.Concert p.pk a.pk f.pk Nothing
                    return $ Repo [a] [i] [f] [p] [m] [] []
                )
                $ it "package (poster)"
                $ imageShouldExist True

            withApp
                ( \pool -> do
                    i <- runS pool $ newImage Db.Thumbnail
                    a <- runS pool $ newArtist "A" Nothing
                    p <- runS pool $ newPackage "P" Nothing a.pk Nothing (Just i.pk)
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    m <- runS pool $ newMovie "M" Db.Concert p.pk a.pk f.pk Nothing
                    return $ Repo [a] [i] [f] [p] [m] [] []
                )
                $ it "package (banner)"
                $ imageShouldExist True

            withApp
                ( \pool -> do
                    i <- runS pool $ newImage Db.Thumbnail
                    a <- runS pool $ newArtist "A" Nothing
                    p <- runS pool $ newPackage "P" Nothing a.pk Nothing Nothing
                    f <- runS pool $ newFile "/a" Nothing Nothing
                    e <- runS pool $ newExtra "E" Db.MusicVideo 1 p.pk a.pk f.pk (Just i.pk)
                    return $ Repo [a] [i] [f] [p] [] [] [e]
                )
                $ it "extra"
                $ imageShouldExist True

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
                $ it "chapter"
                $ imageShouldExist True
