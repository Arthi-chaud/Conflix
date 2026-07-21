module Conflix.Scanner.Path.MetadataParser.PathSpec.Parser (
    parsePathSpecAst,
) where

import Conflix.Scanner.Path.Internal
import Conflix.Scanner.Path.MetadataParser.PathSpec.Type
import Control.Monad.Reader
import Data.Bifunctor (first)
import Data.Char (isAlpha)
import qualified Data.Text as T
import Data.Void (Void)
import Text.Megaparsec
import Text.Megaparsec.Char

type Parser = ParsecT Void T.Text (Reader PathSpecType)
type AstParser = Parser PathSpecAst

parsePathSpecAst :: EnvVarName -> T.Text -> PathSpecType -> Either T.Text PathSpecAst
parsePathSpecAst envVar txt pTy =
    first
        (T.pack . errorBundlePretty)
        (runReader (runParserT parser envVar txt) pTy)
  where
    parser = do
        left <- pPathSpecAsts
        left <$ eof

pPathSpecAsts :: AstParser
pPathSpecAsts = do
    exprs <- some pPathSpecAst
    -- NOTE: Using mconcat inserts an extra `And _ Empty` between nodes
    -- foldr1 does not. So pmatching on input to avoid 'empty list' case
    case exprs of
        [] -> fail "Nothing was parsed"
        (LibraryRoot : DirSlash : rest) -> return $ foldr1 And (LibraryRoot : rest)
        _ -> return $ foldr1 And exprs

pPathSpecAst :: AstParser
pPathSpecAst = pLiteral <|> pOptional <|> pLibraryRoot <|> pMetadata <|> pSlash

pLibraryRoot :: AstParser
pLibraryRoot = LibraryRoot <$ string "<LibraryRoot>"

pLiteral :: AstParser
pLiteral = Literal <$> (escapedChar <|> litChar)
  where
    escapedChar = char '\\' >> (T.singleton <$> anySingle)
    litChar = takeWhile1P Nothing (`notElem` ("()<>/\\" :: String))

pOptional :: AstParser
pOptional = Optional <$> between (char '(') (string ")?") pPathSpecAsts

pMetadata :: AstParser
pMetadata = Metadata <$> between (char '<') (char '>') (pUnambiguousTags <|> pAmbiguousTags <|> fail_)
  where
    fail_ = do
        unknownGroup <- takeWhile1P Nothing isAlpha
        fail $ "Unknown metadata group: " ++ T.unpack unknownGroup

pUnambiguousTags :: Parser PathSpecMetadata
pUnambiguousTags =
    (PackageYear <$ string' "PackageYear")
        <|> (PackageName <$ string' "PackageName")
        <|> (PackageArtist <$ string' "PackageArtist")
        <|> (MovieName <$ string' "MovieName")
        <|> (MovieYear <$ string' "MovieYear")
        <|> (MovieArtist <$ string' "MovieArtist")
        <|> (ExtraArtist <$ string' "ExtraArtist")
        <|> (ExtraType <$ string' "ExtraType")
        <|> (ExtraName <$ string' "ExtraName")
        <|> (ExtraIndex <$ string' "ExtraIndex")
        <|> (AvatarArtist <$ string' "AvatarArtist")

pAmbiguousTags :: Parser PathSpecMetadata
pAmbiguousTags = nameTag <|> artistTag <|> indexTag <|> yearTag <|> typeTag
  where
    nameTag =
        (string' "Name" <|> string' "Title") >> lift ask >>= \case
            File MoviePath -> pure MovieName
            File ExtraPath -> pure ExtraName
            File _ -> fail "Cannot use name/title for images"
            Directory PackagePath -> pure PackageName
    artistTag =
        (string' "Artist" <|> string' "ArtistName") >> lift ask >>= \case
            File MoviePath -> pure MovieArtist
            File ExtraPath -> pure ExtraArtist
            File ArtistAvatarPath -> pure AvatarArtist
            File _ -> fail "Cannot use artist for package images"
            Directory PackagePath -> pure PackageArtist
    indexTag =
        string' "Index" >> lift ask >>= \case
            File ExtraPath -> pure ExtraIndex
            _ -> fail "Can only use index for extras"
    yearTag =
        string' "Year" >> lift ask >>= \case
            File MoviePath -> pure MovieYear
            Directory PackagePath -> pure PackageYear
            _ -> fail "Can only use year for packages and movies"
    typeTag =
        string' "Type" >> lift ask >>= \case
            File ExtraPath -> pure ExtraType
            _ -> fail "Can only use type for extras"

pSlash :: AstParser
pSlash = DirSlash <$ char '/' -- TODO: Handle window's dir separator
