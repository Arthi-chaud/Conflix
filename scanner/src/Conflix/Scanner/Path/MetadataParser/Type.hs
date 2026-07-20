module Conflix.Scanner.Path.MetadataParser.Type (
    MetadataParser (..),
    mkMetadataParser,
    MetadataParserType (..),
) where

import Conflix.Scanner.Path.Internal (EnvVarName)
import Conflix.Scanner.Path.MetadataParser.Expr (MetadataParserExpr)

data MetadataParserType
    = PackagePath
    | MoviePath
    | ExtraPath
    | ArtistImagePath
    | PackagePosterPath
    | PackageBannerPath
    deriving (Eq, Show)

data MetadataParser = MetadataParser
    { envVar :: EnvVarName
    , type_ :: MetadataParserType
    , ast :: MetadataParserExpr
    }

mkMetadataParser :: EnvVarName -> MetadataParserType -> MetadataParserExpr -> MetadataParser
mkMetadataParser = MetadataParser
