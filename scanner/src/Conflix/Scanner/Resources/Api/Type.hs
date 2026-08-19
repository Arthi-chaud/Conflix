module Conflix.Scanner.Resources.Api.Type (Api (..), apiNoop) where

import Conflix.Scanner.Resources.Api.Dto
import qualified Data.Text as T
import Data.UUID

data Api m = Api
    { submitMetadata :: MetadataDto -> m (Maybe RegistrationResponse)
    , getArtistIdByName :: T.Text -> m (Maybe UUID)
    , getPackageIdByName ::
        UUID ->
        -- \^ Id of the package's artist
        T.Text ->
        m (Maybe UUID)
    , submitImage :: ImageUploadDto -> m ()
    }

apiNoop :: (Applicative m) => Api m
apiNoop = Api (\_ -> pure Nothing) (\_ -> pure Nothing) (\_ _ -> pure Nothing) (const $ pure ())
