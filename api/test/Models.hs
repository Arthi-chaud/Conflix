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

import Conflix.Api.Db.Models
import Conflix.Api.Models.Extra ()
import Conflix.Api.Models.Image (toImageColor)
import Conflix.Api.Models.Movie ()
import Conflix.Api.Models.VideoQuality ()
import Data.Aeson.Types
import Data.Functor ((<&>))
import Data.Maybe (isJust)
import GHC.Stack
import Rel8
import Test.Hspec.Wai (WaiExpectation)
import Utils

shouldBeImageModel :: (HasCallStack) => Object -> Image Rel8.Result -> WaiExpectation a
shouldBeImageModel obj image = do
    obj .: "id" `shouldParse` image.uuid
    obj .: "colors" `shouldParse` (fmap (show . toImageColor) <$> image.colors)
    obj .: "blurhash" `shouldParse` image.blurhash
    obj .: "aspect_ratio" `shouldParse` image.aspectRatio
    obj .: "type" `shouldParse` (let Enum ty_ = image.imageType in toJSON ty_)
    obj .: "has_file" `shouldParse` Bool (isJust image.file_pk)

-- | Warning: does not check the 'image' field
shouldBeArtistModel :: (HasCallStack) => Object -> Artist Rel8.Result -> WaiExpectation a
shouldBeArtistModel obj artist = do
    obj .: "name" `shouldParse` artist.name
    obj .: "id" `shouldParse` artist.uuid
    obj .: "registered_at" `shouldParse` artist.registeredAt

shouldBeFileModel :: (HasCallStack) => Object -> File Rel8.Result -> WaiExpectation a
shouldBeFileModel obj file = do
    obj .: "path" `shouldParse` file.path
    obj .: "id" `shouldParse` file.uuid
    obj .: "quality" `shouldParse` (file.quality <&> (\(Enum ty_) -> toJSON ty_))
    obj .: "duration" `shouldParse` file.duration
    obj .: "registered_at" `shouldParse` file.registeredAt

shouldBePackageModel :: (HasCallStack) => Object -> Package Rel8.Result -> WaiExpectation a
shouldBePackageModel obj package = do
    obj .: "name" `shouldParse` package.name
    obj .: "id" `shouldParse` package.uuid
    obj .: "registered_at" `shouldParse` package.registeredAt
    obj .: "release_date" `shouldParse` package.releaseDate

shouldBeMovieModel :: (HasCallStack) => Object -> Movie Rel8.Result -> WaiExpectation a
shouldBeMovieModel obj movie = do
    obj .: "name" `shouldParse` movie.name
    obj .: "id" `shouldParse` movie.uuid
    obj .: "type" `shouldParse` (let Enum ty_ = movie.movieType in toJSON ty_)
    obj .: "registered_at" `shouldParse` movie.registeredAt

shouldBeExtraModel :: (HasCallStack) => Object -> Extra Rel8.Result -> WaiExpectation a
shouldBeExtraModel obj extra = do
    obj .: "name" `shouldParse` extra.name
    obj .: "id" `shouldParse` extra.uuid
    obj .: "index" `shouldParse` extra.index
    obj .: "type" `shouldParse` (let Enum ty_ = extra.extraType in toJSON ty_)
    obj .: "registered_at" `shouldParse` extra.registeredAt

shouldBeChapterModel :: (HasCallStack) => Object -> Chapter Rel8.Result -> WaiExpectation a
shouldBeChapterModel obj chapter = do
    obj .: "name" `shouldParse` chapter.name
    obj .: "id" `shouldParse` chapter.uuid
    obj .: "start_time" `shouldParse` chapter.startTime
    obj .: "end_time" `shouldParse` chapter.endTime
