module Conflix.Scanner.Resources.Api.Dto (
    -- * Registration DTO
    MetadataDto (toValue),
    RegistrationResponse (..),
    toRegistrationDto,

    -- * Image Upload
    avatarMetadataToImageUploadDto,
    imageMetadataToImageUploadDto,
    ImageUploadDto (..),

    -- * Video stats
    VideoFileStatsDto (..),
    VideoQuality (..),
) where

import Conflix.Scanner.Metadata.Lens (HasFilePath (filePath), package')
import Conflix.Scanner.Metadata.Type
import Control.Monad.Identity
import Data.Aeson
import qualified Data.Map as Map
import qualified Data.Text as T
import Data.UUID
import qualified Data.UUID as UUID
import GHC.Generics
import Lens.Micro

newtype MetadataDto = MetadataDto {toValue :: Value}

toRegistrationDto :: Metadata -> Maybe MetadataDto
toRegistrationDto metadata = do
    video <- case metadata of
        Extra extra ->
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
        Movie movie ->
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
    { form :: Map.Map T.Text T.Text
    , sourceFilePath :: T.Text
    }

avatarMetadataToImageUploadDto :: AvatarMetadata -> UUID -> ImageUploadDto
avatarMetadataToImageUploadDto metadata artistId = ImageUploadDto{..}
  where
    Identity sourceFilePath = metadata._filePath
    form =
        Map.fromList
            [ ("resource_type", "artist")
            , ("resource_id", UUID.toText artistId)
            , ("image_type", "avatar")
            , ("image_path", sourceFilePath)
            ]

imageMetadataToImageUploadDto :: ImageMetadata -> UUID -> ImageUploadDto
imageMetadataToImageUploadDto metadata packageId = ImageUploadDto{..}
  where
    Identity sourceFilePath = metadata._filePath
    form =
        Map.fromList
            [ ("resource_type", "package")
            , ("resource_id", UUID.toText packageId)
            ,
                ( "image_type"
                , case metadata._type_ of
                    Banner -> "banner"
                    Poster -> "poster"
                )
            , ("image_path", sourceFilePath)
            ]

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
    deriving (Eq, Show)

instance ToJSON VideoQuality where
    toJSON q = String $ T.pack $ case show q of
        'K' : ps -> ps ++ "k"
        'P' : ps -> ps ++ "p"
        _ -> error "Invalid quality"
