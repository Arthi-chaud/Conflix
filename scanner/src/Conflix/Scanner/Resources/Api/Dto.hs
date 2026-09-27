module Conflix.Scanner.Resources.Api.Dto (
    -- * Registration
    toRegistrationDto,

    -- * Image Upload
    avatarMetadataToImageUploadDto,
    imageMetadataToImageUploadDto,
    ImageUploadDto (..),
    ImageUploadTarget (..),

    -- * Video stats
    VideoFileStatsDto (..),
    VideoQuality (..),

    -- * Chapter
    ChapterDto (..),

    -- * File
    File (..),

    -- * Pagination
    Page (..),
) where

import qualified Conflix.Api.Client.Requests.Registration as Registration
import Conflix.Scanner.Metadata.Lens (HasFilePath (filePath), package')
import Conflix.Scanner.Metadata.Type as M
import Control.Monad.Identity
import Data.Aeson
import Data.ByteString (ByteString)
import qualified Data.Text as T
import Data.UUID
import GHC.Generics
import Lens.Micro

toRegistrationDto :: Metadata -> Maybe Registration.Dto
toRegistrationDto metadata = do
    video <- case metadata of
        M.Extra extra ->
            Just $
                Registration.Extra $
                    Registration.ExtraDto
                        { index = runIdentity extra._index
                        , extraType = runIdentity extra._type_
                        , artistName = runIdentity extra._artistName
                        , name = runIdentity extra._name
                        }
        M.Movie movie ->
            Just $
                Registration.Movie $
                    Registration.MovieDto
                        { movieType = runIdentity movie._type_
                        , artistName = runIdentity movie._artistName
                        , name = runIdentity movie._name
                        }
        _ -> Nothing
    file <- Registration.FileDto . runIdentity <$> (metadata ^? filePath)
    package <-
        metadata ^? package' <&> \package ->
            Registration.PackageDto
                { releaseDate = runIdentity package._releaseDate
                , artistName = runIdentity package._artistName
                , name = runIdentity package._name
                }
    return $ Registration.Dto package file video

data ImageUploadDto = ImageUploadDto
    { targetType :: ImageUploadTarget
    , targetId :: UUID
    , imageType :: ImageType
    , sourceFile :: Either T.Text ByteString
    }

data ImageUploadTarget = Artist | Package | Movie | Extra | Chapter

avatarMetadataToImageUploadDto :: AvatarMetadata -> UUID -> ImageUploadDto
avatarMetadataToImageUploadDto metadata artistId = ImageUploadDto{..}
  where
    Identity sourceFile = Left <$> metadata._filePath
    targetType = Artist
    targetId = artistId
    imageType = ArtistAvatar

imageMetadataToImageUploadDto :: ImageMetadata -> UUID -> ImageUploadDto
imageMetadataToImageUploadDto metadata packageId = ImageUploadDto{..}
  where
    Identity sourceFile = Left <$> metadata._filePath
    targetType = Package
    targetId = packageId
    imageType = metadata._type_

data VideoFileStatsDto = VideoFileStatsDto
    { duration :: Int
    , quality :: Maybe VideoQuality
    }
    deriving stock (Generic)

instance ToJSON VideoFileStatsDto

data VideoQuality
    = K8
    | K4
    | K2
    | P1080
    | P720
    | P576
    | P480
    | P360
    | P240
    deriving stock (Eq, Show)

instance ToJSON VideoQuality where
    toJSON q = String $ T.pack $ case show q of
        'K' : ps -> ps ++ "k"
        'P' : ps -> ps ++ "p"
        _ -> error "Invalid quality"

data ChapterDto = ChapterDto
    { name :: T.Text
    , startTime :: Int
    , endTime :: Int
    , movieId :: UUID
    }
instance ToJSON ChapterDto where
    toJSON c =
        object
            [ "name" .= c.name
            , "start_time" .= c.startTime
            , "end_time" .= c.endTime
            , "movie_id" .= c.movieId
            ]

newtype Page = Page {pageIndex :: Int}

data File = File {uuid :: UUID, path :: T.Text}

instance FromJSON File where
    parseJSON = withObject "File" $ \o ->
        File
            <$> o .: "id"
            <*> o .: "path"
