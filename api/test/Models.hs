{-# LANGUAGE OverloadedStrings #-}

module Models (
    shouldBeImageModel,
    shouldBeArtistModel,
    shouldBeFileModel,
    shouldBePackageModel,
    shouldBeMovieModel,
    shouldBeExtraModel,
    shouldBeChapterModel,
) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Extra ()
import Conflix.Api.Models.Image
import Conflix.Api.Models.Movie ()
import Conflix.Api.Models.VideoQuality ()
import Data.Aeson.Types
import GHC.Stack
import Rel8
import Test.Hspec.Wai (WaiExpectation)
import Utils

shouldBeImageModel :: (HasCallStack) => Object -> Db.Image Rel8.Result -> WaiExpectation a
shouldBeImageModel obj image = do
    obj .: "id" `shouldParse` Db.imageId image
    obj .: "colors" `shouldParse` (fmap (show . toImageColor) <$> Db.imageColors image)
    obj .: "blurhash" `shouldParse` Db.imageBlurhash image
    obj .: "aspect_ratio" `shouldParse` Db.imageAspectRatio image
    obj .: "type" `shouldParse` (let Enum ty_ = Db.imageType image in toJSON ty_)

-- | Warning: does not check the 'image' field
shouldBeArtistModel :: (HasCallStack) => Object -> Db.Artist Rel8.Result -> WaiExpectation a
shouldBeArtistModel obj artist = do
    obj .: "name" `shouldParse` Db.artistName artist
    obj .: "id" `shouldParse` Db.artistId artist
    obj .: "registered_at" `shouldParse` Db.artistRegisteredAt artist

shouldBeFileModel :: (HasCallStack) => Object -> Db.File Rel8.Result -> WaiExpectation a
shouldBeFileModel obj file = do
    obj .: "path" `shouldParse` Db.filePath file
    obj .: "id" `shouldParse` Db.fileId file
    obj .: "quality" `shouldParse` (let Enum ty_ = Db.fileQuality file in toJSON ty_)
    obj .: "duration" `shouldParse` Db.fileDuration file
    obj .: "registered_at" `shouldParse` Db.fileRegisteredAt file

shouldBePackageModel :: (HasCallStack) => Object -> Db.Package Rel8.Result -> WaiExpectation a
shouldBePackageModel obj package = do
    obj .: "name" `shouldParse` Db.packageName package
    obj .: "id" `shouldParse` Db.packageId package
    obj .: "registered_at" `shouldParse` Db.packageRegisteredAt package
    obj .: "release_date" `shouldParse` Db.packageReleaseDate package

shouldBeMovieModel :: (HasCallStack) => Object -> Db.Movie Rel8.Result -> WaiExpectation a
shouldBeMovieModel obj movie = do
    obj .: "name" `shouldParse` Db.movieName movie
    obj .: "id" `shouldParse` Db.movieId movie
    obj .: "type" `shouldParse` (let Enum ty_ = Db.movieType movie in toJSON ty_)
    obj .: "registered_at" `shouldParse` Db.movieRegisteredAt movie

shouldBeExtraModel :: (HasCallStack) => Object -> Db.Extra Rel8.Result -> WaiExpectation a
shouldBeExtraModel obj extra = do
    obj .: "name" `shouldParse` Db.extraName extra
    obj .: "id" `shouldParse` Db.extraId extra
    obj .: "index" `shouldParse` Db.extraIndex extra
    obj .: "type" `shouldParse` (let Enum ty_ = Db.extraType extra in toJSON ty_)
    obj .: "registered_at" `shouldParse` Db.extraRegisteredAt extra

shouldBeChapterModel :: (HasCallStack) => Object -> Db.Chapter Rel8.Result -> WaiExpectation a
shouldBeChapterModel obj chapter = do
    obj .: "name" `shouldParse` Db.chapterName chapter
    obj .: "id" `shouldParse` Db.chapterId chapter
    obj .: "start_time" `shouldParse` Db.chapterStartTime chapter
    obj .: "end_time" `shouldParse` Db.chapterEndTime chapter
