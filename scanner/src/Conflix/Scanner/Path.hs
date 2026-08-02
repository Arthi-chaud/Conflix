module Conflix.Scanner.Path (
    pathMatchersFromEnv,
    parseMetadata,
    PathMatchers (..),
) where

import Conflix.Scanner.Metadata
import Conflix.Scanner.Path.GlobMatcher
import Conflix.Scanner.Path.Internal
import Conflix.Scanner.Path.PathSpec.Assembled
import Conflix.Scanner.Path.PathSpec.Compiled
import Conflix.Scanner.Path.PathSpec.Parser
import Conflix.Scanner.Path.PathSpec.Type
import Conflix.Scanner.Path.UnparsedPathMatcher
import Control.Applicative ((<|>))
import Control.Monad
import Data.Either (partitionEithers)
import Data.Functor
import Data.List (isPrefixOf)
import Data.Maybe (mapMaybe)
import qualified Data.Text as T
import System.Environment (getEnvironment)

data PathMatchers = PathMatchers {globs :: [GlobMatcher], pathSpecs :: [CompiledPathSpec]}

pathMatchersFromEnv :: IO (Either T.Text PathMatchers)
pathMatchersFromEnv = do
    env <- getEnvironment
    let unparsedMatchers = mapMaybe (uncurry mkUnparsedMatcher) env
        (errs, (globs, pathSpecs)) = partitionEithers <$> partitionEithers (parseMatcher <$> unparsedMatchers)
    pure $
        if not (null errs)
            then Left $ T.unlines errs
            else
                let compiledPathSpecs = compilePathSpec `mapMaybe` assemblePathSpecs pathSpecs
                 in Right $ PathMatchers globs compiledPathSpecs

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

parseMetadata :: [CompiledPathSpec] -> Path -> Maybe Metadata
parseMetadata pathSpecs fp =
    foldl
        (<|>)
        Nothing
        (pathSpecs <&> (runPathSpec fp >=> complete))
