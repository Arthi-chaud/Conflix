module Conflix.Scanner.Path.MetadataParser.PathSpec.Parser (
    parsePathSpecAst,
) where

import Conflix.Scanner.Path.Internal
import Conflix.Scanner.Path.MetadataParser.CatchGroup
import Conflix.Scanner.Path.MetadataParser.PathSpec.Type
import Data.Bifunctor (first)
import qualified Data.Text as T
import Data.Void (Void)
import Text.Megaparsec
import Text.Megaparsec.Char

type Parser = Parsec Void T.Text
type ExprParser = Parser PathSpecAst

parsePathSpecAst :: EnvVarName -> T.Text -> Either T.Text PathSpecAst
parsePathSpecAst envVar txt =
    first
        (T.pack . errorBundlePretty)
        (runParser parser envVar txt)
  where
    parser = do
        left <- pPathSpecAsts
        left <$ eof

pPathSpecAsts :: ExprParser
pPathSpecAsts = do
    exprs <- some pPathSpecAst
    -- NOTE: Using mconcat inserts an extra `And _ Empty` between nodes
    -- foldr1 does not. So pmatching on input to avoid 'empty list' case
    case exprs of
        [] -> fail "Nothing was parsed"
        (LibraryRoot : DirSlash : rest) -> return $ foldr1 And (LibraryRoot : rest)
        _ -> return $ foldr1 And exprs

pPathSpecAst :: ExprParser
pPathSpecAst = pLiteral <|> pOptional <|> pLibraryRoot <|> pGroup <|> pSlash

pLibraryRoot :: ExprParser
pLibraryRoot = LibraryRoot <$ string "<LibraryRoot>"

pLiteral :: ExprParser
pLiteral = Literal <$> (escapedChar <|> litChar)
  where
    escapedChar = char '\\' >> (T.singleton <$> anySingle)
    litChar = takeWhile1P Nothing (`notElem` ("()<>/\\" :: String))

pOptional :: ExprParser
pOptional = Optional <$> between (char '(') (string ")?") pPathSpecAsts

pGroup :: ExprParser
pGroup = CatchGroup <$> between (char '<') (char '>') pCatchGroup

pSlash :: ExprParser
pSlash = DirSlash <$ char '/' -- TODO: Handle window's dir separator
