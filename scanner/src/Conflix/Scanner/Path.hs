module Conflix.Scanner.Path (
    pathProcessorsFromEnv,
) where

import Conflix.Scanner.Path.GlobMatcher
import Conflix.Scanner.Path.MetadataParser.PathSpec.Parser
import Conflix.Scanner.Path.MetadataParser.PathSpec.Type
import Conflix.Scanner.Path.UnparsedPathMatcher
import Control.Applicative ((<|>))
import Data.Either (partitionEithers)
import Data.List (isPrefixOf)
import Data.Maybe (mapMaybe)
import qualified Data.Text as T
import System.Environment (getEnvironment)

pathProcessorsFromEnv :: IO (Either T.Text ([GlobMatcher], [PathSpec]))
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
    match "PACKAGE_PATH" (Spec $ Directory PackagePath)
        <|> match "MOVIE_PATH" (Spec $ File MoviePath)
        <|> match "EXTRA_PATH" (Spec $ File ExtraPath)
        <|> match "PACKAGE_POSTER_PATH" (Spec $ File PackagePosterPath)
        <|> match "PACKAGE_BANNER_PATH" (Spec $ File PackageBannerPath)
        <|> match "FILE_IGNORE" (Glob IgnorePath)
  where
    match key matcherType =
        if key == matcherName || (key <> "_") `isPrefixOf` matcherName
            then
                Just $
                    UnparsedPathMatcher matcherName matcherType (T.pack matcherValue)
            else Nothing

parseMatcher :: UnparsedPathMatcher -> Either T.Text (Either GlobMatcher PathSpec)
parseMatcher pm = case pm.type_ of
    Glob globType ->
        Left . mkGlobMatcher pm.envVar globType
            <$> parseGlobMatcher pm.envVar pm.textValue
    Spec specType ->
        Right . mkPathSpec pm.envVar specType
            <$> parsePathSpecAst pm.envVar pm.textValue specType
