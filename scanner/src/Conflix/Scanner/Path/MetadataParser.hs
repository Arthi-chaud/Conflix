module Conflix.Scanner.Path.MetadataParser (
    -- * Path Specs
    mkPathSpec,
    PathSpec,
    PathSpec_ (..),
    CompiledPathSpec (..),

    -- * Type enums
    PathSpecType (..),
    FilePathSpecType (..),
    DirectoryPathSpecType (..),
    PathSpecMetadata (..),

    -- * Ast
    PathSpecAst (..),

    -- * Functions
    parsePathSpecAst,
    assemblePathSpecs,
    compilePathSpec,
    parseMetadata,
) where

import Conflix.Scanner.Metadata (PartialMetadata)
import Conflix.Scanner.Path.Internal
import Conflix.Scanner.Path.MetadataParser.PathSpec.Assembled
import Conflix.Scanner.Path.MetadataParser.PathSpec.Compiled
import Conflix.Scanner.Path.MetadataParser.PathSpec.Parser
import Conflix.Scanner.Path.MetadataParser.PathSpec.Type
import Control.Applicative ((<|>))

parseMetadata :: [CompiledPathSpec] -> Path -> Maybe PartialMetadata
parseMetadata pathSpecs fp =
    foldl
        (<|>)
        Nothing
        (runPathSpec fp <$> pathSpecs)
