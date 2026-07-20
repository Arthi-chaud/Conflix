module Conflix.Scanner.Path.UnparsedPathMatcher (
    UnparsedPathMatcher (..),
    UnparsedPathMatcherType (..),
) where

import Conflix.Scanner.Path.GlobMatcher (GlobMatcherType)
import Conflix.Scanner.Path.Internal (EnvVarName)
import Conflix.Scanner.Path.MetadataParser.Type (MetadataParserType)
import qualified Data.Text as T

data UnparsedPathMatcherType
    = Glob GlobMatcherType
    | Metadata MetadataParserType
    deriving (Eq, Show)

data UnparsedPathMatcher = UnparsedPathMatcher
    { envVar :: EnvVarName
    , type_ :: UnparsedPathMatcherType
    , textValue :: T.Text
    }
