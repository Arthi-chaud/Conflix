module Conflix.Scanner.Resources.Api.Dto (
    MetadataDto (toValue),
    RegistrationResponse (..),
    toRegistrationDto,
) where

import Conflix.Scanner.Metadata.Lens (HasFilePath (filePath), package')
import Conflix.Scanner.Metadata.Type
import Control.Monad.Identity
import Data.Aeson
import qualified Data.Text as T
import Data.UUID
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
    }

instance FromJSON RegistrationResponse where
    parseJSON = withObject "RegistrationResponse" $ \o -> do
        videoId <- o .: "video_id"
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

-- data ImageUploadDto = ImageUploadDto
--     { form :: Map T.Text T.Text
--     , sourceFilePath :: T.Text
--     }
--
-- -- | Returns the info to submit in the image upload form
-- toImageUploadDto :: Metadata -> Maybe ImageUploadDto
-- toImageUploadDto metadata = do
--     form <- case metadata of
--         Avatar a -> Just $ Map.fromList [("resource_type", "artist"), ("")]
--         _ -> Nothing
--     formWith
--     let sourceFilePath = runIdentity $ metadata ^. filePath
--     return ImageUploadDto{..}
