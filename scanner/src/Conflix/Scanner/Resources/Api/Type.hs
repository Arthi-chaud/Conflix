module Conflix.Scanner.Resources.Api.Type (Api (..), apiNoop) where

import Conflix.Scanner.Metadata
import Data.UUID

newtype Api m = Api {submitMetadata :: Metadata -> m UUID}

apiNoop :: (Applicative m) => Api m
apiNoop = Api $ \_ -> pure nil
