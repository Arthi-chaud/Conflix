module Conflix.Scanner.Path.MetadataParser.Expr (
    MetadataParserExpr (..),
    parseMetadataParserExpr,
) where

import Conflix.Scanner.Path.Internal
import Data.Bifunctor (first)
import Data.Char
import qualified Data.Text as T
import Data.Void (Void)
import Text.Megaparsec
import Text.Megaparsec.Char

data MetadataParserExpr
    = Optional !MetadataParserExpr
    | LibraryRoot
    | Group !T.Text
    | DirSlash
    | Literal !T.Text
    | And !MetadataParserExpr !MetadataParserExpr
    | Empty
    deriving stock (Eq, Show)

instance Semigroup MetadataParserExpr where
    (<>) = And
instance Monoid MetadataParserExpr where
    mempty = Empty

type Parser = Parsec Void T.Text
type ExprParser = Parser MetadataParserExpr

parseMetadataParserExpr :: EnvVarName -> T.Text -> Either T.Text MetadataParserExpr
parseMetadataParserExpr envVar txt =
    first
        (T.pack . errorBundlePretty)
        (runParser parser envVar txt)
  where
    parser = do
        left <- pMetadataParserExprs
        left <$ eof

pMetadataParserExprs :: ExprParser
pMetadataParserExprs = do
    exprs <- some pMetadataParserExpr
    -- NOTE: Using mconcat inserts an extra `And _ Empty` between nodes
    -- foldr1 does not. So pmatching on input to avoid 'empty list' case
    pure $ case exprs of
        [] -> Empty
        (LibraryRoot : DirSlash : rest) -> foldr1 And (LibraryRoot : rest)
        _ -> foldr1 And exprs

pMetadataParserExpr :: ExprParser
pMetadataParserExpr = pLiteral <|> pOptional <|> pLibraryRoot <|> pGroup <|> pSlash

pLibraryRoot :: ExprParser
pLibraryRoot = LibraryRoot <$ string "<LibraryRoot>"

pLiteral :: ExprParser
pLiteral = Literal <$> (escapedChar <|> litChar)
  where
    escapedChar = char '\\' >> (T.singleton <$> anySingle)
    litChar = takeWhile1P Nothing (`notElem` ("()<>/\\" :: String))

pOptional :: ExprParser
pOptional = Optional <$> between (char '(') (string ")?") pMetadataParserExprs

pGroup :: ExprParser
pGroup = Group <$> between (char '<') (char '>') pGroupName
  where
    pGroupName :: Parser T.Text
    -- TODO: Validate that the first character is uppercase
    pGroupName = takeWhile1P Nothing isAlpha

pSlash :: ExprParser
pSlash = DirSlash <$ char '/' -- TODO: Handle window's dir separator
