module Conflix.Scanner.Path.MetadataParser (
    PathSpec (..),
    PathSpecType (..),
    PathSpecMetadata (..),
    PathSpecAst (..),
    parsePathSpecAst,
    assemblePathSpecs,
) where

import Conflix.Scanner.Path.MetadataParser.PathSpec.Assemble
import Conflix.Scanner.Path.MetadataParser.PathSpec.Parser
import Conflix.Scanner.Path.MetadataParser.PathSpec.Type
