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
) where

import Conflix.Scanner.Metadata (PartialMetadata)
import Conflix.Scanner.Path.Internal
import Conflix.Scanner.Path.MetadataParser.PathSpec.Assembled
import Conflix.Scanner.Path.MetadataParser.PathSpec.Compiled
import Conflix.Scanner.Path.MetadataParser.PathSpec.Parser
import Conflix.Scanner.Path.MetadataParser.PathSpec.Type
import Control.Applicative ((<|>))
import Data.Text.Encoding (encodeUtf8)

parseMetadata :: [CompiledPathSpec] -> Path -> Maybe PartialMetadata
parseMetadata pathSpecs fp =
    foldl
        (<|>)
        Nothing
        (flip parseMetadata_ fp <$> pathSpecs)

parseMetadata_ :: CompiledPathSpec -> Path -> Maybe PartialMetadata
parseMetadata_ pathSpec fp = do
    Nothing
