{-# LANGUAGE OverloadedStrings #-}

module Endpoints.RegistrationSpec (spec) where

import Conflix.Api.Db.Models
import Conflix.Api.Models.Registration as Reg
import qualified Conflix.Api.Models.Registration as DTO
import Data.Aeson (encode, object, (.:), (.=))
import Data.Time
import qualified Data.UUID as UUID
import Network.HTTP.Types (methodPost)
import Network.Wai.Test (SResponse)
import Rel8 (Enum (Enum))
import Seed.Default
import SetupApp
import Test.Hspec
import Test.Hspec.Wai
import Utils

spec :: Spec
spec = withApp defaultRepo $ do
    describe "Expected" $ do
        it "should add movie to new package, with new package" $ do
            let dto = RegistrationDTO defaultPackage defaultFile (DTO.Movie defaultMovie)
            res <- runRegister dto
            statusShouldBe201 res
            obj <- decodeJSONResObject res

            -- Extracting ids from payload
            packageArtistId <- parse_ (obj .: "package_artist" >>= (.: "id"))
            packageArtistIsNew <- parse_ (obj .: "package_artist" >>= (.: "is_new"))
            extraArtistId <- parse_ (obj .: "video_artist" >>= (.: "id"))
            extraArtistIsNew <- parse_ (obj .: "video_artist" >>= (.: "is_new"))
            packageId <- parse_ (obj .: "package" >>= (.: "id"))
            packageIsNew <- parse_ (obj .: "package" >>= (.: "is_new"))
            movieId <- parse_ (obj .: "video_id")
            -- the artist should have been created for that video
            liftSpec $ packageArtistIsNew `shouldBe` True
            liftSpec $ extraArtistIsNew `shouldBe` True
            -- the package should have been created for that video
            liftSpec $ packageIsNew `shouldBe` True

            -- the artist of the package should be the artist of the video
            liftSpec $ extraArtistId `shouldBe` packageArtistId

            -- the package has been created
            packageRes <- get ("/packages/" <> UUID.toASCIIBytes packageId <> "?with=artist")
            statusShouldBe200 packageRes
            package <- decodeJSONResObject packageRes
            actualArtistId <- parse_ ((package .: "artist") >>= (.: "id"))
            liftSpec $ actualArtistId `shouldBe` packageArtistId

            -- the movie has been created
            movieRes <- get ("/movies/" <> UUID.toASCIIBytes movieId <> "?with=artist,package")
            statusShouldBe200 movieRes
            movie <- decodeJSONResObject movieRes
            movie .: "name" `shouldParse` defaultMovie.name
            movie .: "type" `shouldParse` defaultMovie.movieType
            actualMPackageId <- parse_ ((movie .: "package") >>= (.: "id"))
            liftSpec $ actualMPackageId `shouldBe` packageId
            actualMArtistId <- parse_ ((movie .: "artist") >>= (.: "id"))
            liftSpec $ actualArtistId `shouldBe` actualMArtistId

            -- the artist has been created
            packageArtistRes <- get ("/artists/" <> UUID.toASCIIBytes packageArtistId)
            packageArtist <- decodeJSONResObject packageArtistRes
            packageArtist .: "name" `shouldParse` dto.package.artistName
            packageArtist .: "id" `shouldParse` packageArtistId

        it "should add extra to existing package, with existing artist" $ do
            existingExtra <- artist1Package1Extra <$> getState
            existingPackage <- artist1Package1 <$> getState
            existingArtist <- artist1 <$> getState
            let dto =
                    RegistrationDTO
                        (PackageDTO existingArtist.name existingPackage.name existingPackage.releaseDate)
                        defaultFile{DTO.path = "/path1"}
                        (Reg.Extra $ ExtraDTO (existingExtra.name <> "1") (let Enum e = existingExtra.extraType in e) Nothing existingArtist.name)
            res <- runRegister dto
            statusShouldBe201 res
            obj <- decodeJSONResObject res

            -- Extracting Ids
            packageArtistId <- parse_ (obj .: "package_artist" >>= (.: "id"))
            packageArtistIsNew <- parse_ (obj .: "package_artist" >>= (.: "is_new"))
            extraArtistId <- parse_ (obj .: "video_artist" >>= (.: "id"))
            extraArtistIsNew <- parse_ (obj .: "video_artist" >>= (.: "is_new"))
            -- Package Artist's Id should match
            liftSpec $ packageArtistId `shouldBe` existingArtist.uuid
            -- Extra Artist's Id should match
            liftSpec $ extraArtistId `shouldBe` existingArtist.uuid

            -- No parent resources shoud have been created
            liftSpec $ packageArtistIsNew `shouldBe` False
            liftSpec $ extraArtistIsNew `shouldBe` False

            -- the package has been created
            packageId <- parse_ (obj .: "package" >>= (.: "id"))
            packageIsNew <- parse_ (obj .: "package" >>= (.: "is_new"))
            liftSpec $ packageId `shouldBe` existingPackage.uuid
            liftSpec $ packageIsNew `shouldBe` False

    describe "Errors" $ do
        it "path already taken" $ do
            existingFile <- file1 <$> getState
            let dto = RegistrationDTO defaultPackage defaultFile{DTO.path = existingFile.path} (Reg.Movie defaultMovie{DTO.name = "AA"})
            res <- runRegister dto
            obj <- decodeJSONResObject res
            obj .: "error" `shouldParse` fmtRegistrationError FileAlreadyExists
            statusShouldBe409 res

        it "path is relative" $ do
            let dto = RegistrationDTO defaultPackage defaultFile{DTO.path = "../a/b/c"} (Reg.Movie defaultMovie)
            res <- runRegister dto
            obj <- decodeJSONResObject res
            obj .: "error" `shouldParse` fmtRegistrationError InvalidFilePath
            statusShouldBe409 res

        it "path contains \"..\"" $ do
            let dto = RegistrationDTO defaultPackage defaultFile{DTO.path = "/a/../c"} (Reg.Movie defaultMovie)
            res <- runRegister dto
            obj <- decodeJSONResObject res
            obj .: "error" `shouldParse` fmtRegistrationError InvalidFilePath
            statusShouldBe409 res

        it "movie name already used for artist" $ do
            existingMovie <- artist1Movie1 <$> getState
            existingArtist <- artist1 <$> getState
            let dto =
                    RegistrationDTO
                        defaultPackage
                        defaultFile
                        (Reg.Movie defaultMovie{DTO.artistName = existingArtist.name, DTO.name = existingMovie.name})
            res <- runRegister dto
            obj <- decodeJSONResObject res
            obj .: "error" `shouldParse` fmtRegistrationError MovieAlreadyExists
            statusShouldBe409 res
        it "extra name already used in package" $ do
            existingExtra <- artist1Package1Extra <$> getState
            existingPackage <- artist1Package1 <$> getState
            let dto =
                    RegistrationDTO
                        defaultPackage{DTO.name = existingPackage.name}
                        defaultFile
                        (Reg.Extra defaultExtra{DTO.name = existingExtra.name})
            res <- runRegister dto
            obj <- decodeJSONResObject res
            obj .: "error" `shouldParse` fmtRegistrationError ExtraAlreadyExists
            statusShouldBe409 res
  where
    defaultFile = FileDTO{quality = Nothing, path = "/path", duration = Nothing}
    defaultExtra = ExtraDTO{artistName = "Cher", index = Just 1, extraType = MusicVideo, name = "Strong Enough"}
    defaultMovie = MovieDTO{artistName = "Cher", movieType = Concert, name = "Live in Concert"}
    defaultPackage = PackageDTO{artistName = "Cher", name = "Live in Concert", releaseDate = Just $ parseTimeOrError False defaultTimeLocale "%Y-%m-%d" "2000-01-01"}
    runRegister :: RegistrationDTO -> WaiSession s SResponse
    runRegister dto = request methodPost "/register" [("Content-Type", "application/json")] (encode json)
      where
        json = object ["package" .= packageJson, "file" .= fileJson, "video" .= videoJson]
        packageJson = object ["artist_name" .= dto.package.artistName, "name" .= dto.package.name, "release_date" .= dto.package.releaseDate]
        fileJson = object ["path" .= dto.file.path, "quality" .= dto.file.quality, "duration" .= dto.file.duration]
        videoJson = case dto.video of
            Reg.Movie mdto -> object ["name" .= mdto.name, "movie_type" .= mdto.movieType, "artist_name" .= mdto.artistName]
            Reg.Extra edto -> object ["name" .= edto.name, "extra_type" .= edto.extraType, "artist_name" .= edto.artistName, "index" .= edto.index]
