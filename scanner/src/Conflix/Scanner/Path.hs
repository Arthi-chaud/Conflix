module Conflix.Scanner.Path (
    pathProcessorsFromEnv,
) where

import Conflix.Scanner.Path.GlobMatcher
import Conflix.Scanner.Path.MetadataParser
import Conflix.Scanner.Path.MetadataParser.Type (MetadataParser, mkMetadataParser)
import Conflix.Scanner.Path.UnparsedPathMatcher
import Control.Applicative ((<|>))
import Data.Either (partitionEithers)
import Data.List (isPrefixOf)
import Data.Maybe (mapMaybe)
import qualified Data.Text as T
import System.Environment (getEnvironment)

pathProcessorsFromEnv :: IO (Either T.Text ([GlobMatcher], [MetadataParser]))
pathProcessorsFromEnv = do
    env <- getEnvironment
    let unparsedMatchers = mapMaybe (uncurry mkUnparsedMatcher) env
        (errs, matchers) = partitionEithers <$> partitionEithers (parseMatcher <$> unparsedMatchers)
    return $
        if null errs
            then Right matchers
            else Left $ T.unlines errs

mkUnparsedMatcher :: String -> String -> Maybe UnparsedPathMatcher
mkUnparsedMatcher matcherName matcherValue =
    match "PACKAGE_PATH" (Metadata PackagePath)
        <|> match "MOVIE_PATH" (Metadata MoviePath)
        <|> match "EXTRA_PATH" (Metadata ExtraPath)
        <|> match "PACKAGE_POSTER_PATH" (Metadata PackagePosterPath)
        <|> match "PACKAGE_BANNER_PATH" (Metadata PackageBannerPath)
        <|> match "FILE_IGNORE" (Glob IgnorePath)
  where
    match key matcherType =
        if key == matcherName || (key <> "_") `isPrefixOf` matcherName
            then
                Just $
                    UnparsedPathMatcher matcherName matcherType (T.pack matcherValue)
            else Nothing

parseMatcher :: UnparsedPathMatcher -> Either T.Text (Either GlobMatcher MetadataParser)
parseMatcher pm = case pm.type_ of
    Glob globType ->
        Left . mkGlobMatcher pm.envVar globType
            <$> parseGlobMatcher pm.envVar pm.textValue
    Metadata globType ->
        Right . mkMetadataParser pm.envVar globType
            <$> parseMetadataParserExpr pm.envVar pm.textValue
