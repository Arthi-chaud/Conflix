module Conflix.Scanner.Resources.Api.Type (Api (..), apiNoop) where

import Conflix.Scanner.Resources.Api.Dto

newtype Api m = Api {submitMetadata :: MetadataDto -> m (Maybe RegistrationResponse)}

apiNoop :: (Applicative m) => Api m
apiNoop = Api $ \_ -> pure Nothing
