module Conflix.Scanner.Metadata.DTO (toRegistrationDto) where

import Conflix.Scanner.Metadata.Lens (HasFilePath (filePath), package')
import Conflix.Scanner.Metadata.Type
import Control.Monad.Identity
import Data.Aeson
import qualified Data.Text as T
import Lens.Micro

-- | Returns a JSON object ready to be POST-ed to the API
toRegistrationDto :: Metadata -> Maybe Value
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
    return $ object ["package" .= package, "file" .= file, "video" .= video]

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
