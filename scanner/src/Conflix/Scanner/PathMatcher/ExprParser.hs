module Conflix.Scanner.PathMatcher.ExprParser (parsePathMatcherExpr) where

import Conflix.Scanner.PathMatcher.Types
import Data.Char (isAlpha)
import qualified Data.Text as T
import Data.Void (Void)
import Text.Megaparsec
import Text.Megaparsec.Char

type Parser = Parsec Void T.Text

parsePathMatcherExpr :: Parser PathMatcherExpr
parsePathMatcherExpr = do
    left <- pPathMatcherExprs
    left <$ eof

pPathMatcherExprs :: Parser PathMatcherExpr
pPathMatcherExprs = do
    exprs <- some pPathMatcherExpr
    -- NOTE: Using mconcat inserts an extra `And _ Empty` between nodes
    -- foldr1 does not. So pmatching on input to avoid 'empty list' case
    pure $ case exprs of
        [] -> Empty
        _ -> foldr1 And exprs

pPathMatcherExpr :: Parser PathMatcherExpr
pPathMatcherExpr = pLiteral <|> pOptional <|> pGroup <|> pSlash

pLiteral :: Parser PathMatcherExpr
pLiteral = Literal <$> (escapedChar <|> litChar)
  where
    escapedChar = char '\\' >> (T.singleton <$> anySingle)
    litChar = takeWhile1P Nothing (`notElem` ("()<>/\\" :: String))

pOptional :: Parser PathMatcherExpr
pOptional = Optional <$> between (char '(') (string ")?") pPathMatcherExprs

pGroup :: Parser PathMatcherExpr
pGroup = Group <$> between (char '<') (char '>') pGroupName
  where
    pGroupName :: Parser T.Text
    -- TODO: Validate that the first character is uppercase
    pGroupName = takeWhile1P Nothing isAlpha

pSlash :: Parser PathMatcherExpr
pSlash = DirSlash <$ char '/' -- TODO: Handle window's dir separator
