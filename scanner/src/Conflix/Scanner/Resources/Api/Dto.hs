module Conflix.Scanner.Resources.Api.Dto (
    -- * Registration
    toRegistrationDto,

    -- * Image Upload
    avatarMetadataToImageDto,
    imageMetadataToImageDto,
) where

import Conflix.Api.Client.Requests.Image (ImageType (..))
import qualified Conflix.Api.Client.Requests.Image as Image
import qualified Conflix.Api.Client.Requests.Registration as Registration
import Conflix.Scanner.Metadata.Lens (HasFilePath (filePath), package')
import Conflix.Scanner.Metadata.Type as M
import Control.Monad.Identity
import Data.UUID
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

avatarMetadataToImageDto :: AvatarMetadata -> UUID -> Image.Dto
avatarMetadataToImageDto metadata artistId = Image.Dto{..}
  where
    Identity sourceFile = Image.FilePath <$> metadata._filePath
    targetType = Image.Artist
    targetId = artistId
    imageType = ArtistAvatar

imageMetadataToImageDto :: ImageMetadata -> UUID -> Image.Dto
imageMetadataToImageDto metadata packageId = Image.Dto{..}
  where
    Identity sourceFile = Image.FilePath <$> metadata._filePath
    targetType = Image.Package
    targetId = packageId
    imageType = metadata._type_
