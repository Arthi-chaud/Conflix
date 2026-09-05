module Conflix.Scanner.Resources.Api.Dto (
    -- * Registration DTO
    MetadataDto (toValue),
    RegistrationResponse (..),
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

import Conflix.Scanner.Metadata.Lens (HasFilePath (filePath), package')
import Conflix.Scanner.Metadata.Type as M
import Control.Monad.Identity
import Data.Aeson
import Data.ByteString (ByteString)
import qualified Data.Text as T
import Data.UUID
import GHC.Generics
import Lens.Micro

newtype MetadataDto = MetadataDto {toValue :: Value}

toRegistrationDto :: Metadata -> Maybe MetadataDto
toRegistrationDto metadata = do
    video <- case metadata of
        M.Extra extra ->
            Just $
                object
                    [ "name" .= extra._name
                    , "index" .= extra._index
                    , "artist_name" .= extra._artistName
                    , "extra_type" .= case runIdentity extra._type_ of
                        Trailer -> "trailer" :: T.Text
                        Interview -> "interview"
                        BehindTheScenes -> "behind_the_scenes"
                        MusicVideo -> "music_video"
                        AlternateView -> "alternate_view"
                        Backdrops -> "backdrops"
                        Performance -> "performance"
                        OtherExtra -> "other"
                    ]
        M.Movie movie ->
            Just $
                object
                    [ "name" .= movie._name
                    , "artist_name" .= movie._artistName
                    , "movie_type" .= case runIdentity movie._type_ of
                        Concert -> "concert" :: T.Text
                        Documentary -> "documentary"
                        RealMovie -> "movie"
                        OtherMovie -> "other"
                    ]
        _ -> Nothing
    file <- metadata ^? filePath <&> \fp -> object ["path" .= fp]
    package <-
        metadata ^? package' <&> \package ->
            object
                [ "artist_name" .= package._artistName
                , "name" .= package._name
                , "release_date" .= package._releaseDate
                ]
    return $ MetadataDto $ object ["package" .= package, "file" .= file, "video" .= video]

data RegistrationResponse = RegistrationResponse
    { packageArtistId :: UUID
    , videoArtistId :: UUID
    , videoId :: UUID
    , packageId :: UUID
    , fileId :: UUID
    }

instance FromJSON RegistrationResponse where
    parseJSON = withObject "RegistrationResponse" $ \o -> do
        videoId <- o .: "video_id"
        fileId <- o .: "file_id"
        packageId <- do
            pA <- o .: "package"
            pA .: "id"
        packageArtistId <- do
            pA <- o .: "package_artist"
            pA .: "id"
        videoArtistId <- do
            vA <- o .: "video_artist"
            vA .: "id"
        return RegistrationResponse{..}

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
