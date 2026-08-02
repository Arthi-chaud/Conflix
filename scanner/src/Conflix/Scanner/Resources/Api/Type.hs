module Conflix.Scanner.Resources.Api.Type (Api (..), apiNoop) where

import Conflix.Scanner.Metadata

newtype Api m = Api {submitMetadata :: Metadata -> m ()}

apiNoop :: (Applicative m) => Api m
apiNoop = Api $ \_ -> pure ()
