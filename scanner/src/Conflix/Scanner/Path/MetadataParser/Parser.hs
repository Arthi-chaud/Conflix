module Conflix.Scanner.Path.MetadataParser.Parser (PathParser) where

import Conflix.Scanner.Metadata
import Conflix.Scanner.Path.MetadataParser.Assemble
import Data.Functor ((<&>))
import Data.List (sortOn)
import qualified Data.Text as T
import Data.Void
import Text.Megaparsec (Parsec, runParser)

type PathParser = Parsec Void T.Text PartialMetadata

runPathParser :: FilePath -> PathParser -> Maybe PartialMetadata
runPathParser fp parser = either (const Nothing) Just (runParser parser fp (T.pack fp))

-- pathParser :: [MetadataParser] -> PathParser
-- pathParser parsers = undefined
--   where
--     assembledParsers = assembleParsers parsers
