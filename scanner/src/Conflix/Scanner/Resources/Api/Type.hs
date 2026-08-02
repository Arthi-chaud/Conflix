module Conflix.Scanner.Resources.Api.Type (Api (..), apiNoop) where

data Api (m :: * -> *) = Api

apiNoop :: Api m
apiNoop = Api
