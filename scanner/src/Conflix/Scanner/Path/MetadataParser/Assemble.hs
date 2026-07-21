module Conflix.Scanner.Path.MetadataParser.Assemble (assembleParsers) where

import Conflix.Scanner.Metadata
import Conflix.Scanner.Path.MetadataParser.Expr
import Conflix.Scanner.Path.MetadataParser.Type
import Data.Functor ((<&>))
import Data.List (sortOn)
import qualified Data.Text as T
import Data.Void
import Text.Megaparsec (Parsec, runParser)

-- TODO: Add slash between if needed

-- | The returned parsers are ordered by probability of file type
assembleParsers :: [MetadataParser] -> [MetadataParserExpr]
assembleParsers parsers = movieMatchers ++ extraMatchers ++ posterMatchers ++ artistPosterMatchers ++ bannerMatchers
  where
    bannerMatchers = concatParsers parsers [PackagePath, PackageBannerPath]
    posterMatchers = concatParsers parsers [PackagePath, PackagePosterPath]
    artistPosterMatchers = concatParsers parsers [ArtistImagePath]
    extraMatchers = concatParsers parsers [PackagePath, ExtraPath]
    movieMatchers = concatParsers parsers [MoviePath] ++ concatParsers parsers [PackagePath, MoviePath]

concatParsers ::
    -- | The list of parsers
    [MetadataParser] ->
    -- | The list of types, says what the order of the parser, using their type
    [MetadataParserType] ->
    [MetadataParserExpr]
concatParsers parsers tys = concatParsers_ parsers tys 0

concatParsers_ :: [MetadataParser] -> [MetadataParserType] -> Int -> [MetadataParserExpr]
concatParsers_ _ [] _ = []
concatParsers_ parsers (ty : tys) i = do
    let tyParsers = concatParsers_ parsers tys (i + 1)
    tyParser <- sort_ $ filter (\p -> p.type_ == ty) parsers
    fmap (tyParser.ast <>) tyParsers
  where
    sort_ =
        if i == 0
            then sortOn (not . startsAtLibraryRoot . (.ast))
            else filter (not . startsAtLibraryRoot . (.ast))

startsAtLibraryRoot :: MetadataParserExpr -> Bool
startsAtLibraryRoot = \case
    (And LibraryRoot _) -> True
    _ -> False
