module Conflix.Scanner.PathMatcher (pathMatchersFromEnv) where

import Conflix.Scanner.PathMatcher.Types
import Control.Applicative ((<|>))
import Data.Bifunctor (Bifunctor (first))
import Data.Either (partitionEithers)
import Data.Functor ((<&>))
import Data.List (isPrefixOf)
import Data.Maybe (mapMaybe)
import qualified Data.Text as T
import Data.Void
import System.Environment (getEnvironment)
import Text.Megaparsec (Parsec, errorBundlePretty, runParser)

pathMatchersFromEnv :: IO (Maybe T.Text, [ParsedPathMatcher])
pathMatchersFromEnv = do
    env <- getEnvironment
    let unparsedMatchers = mapMaybe (uncurry mkUnparsedMatcher) env
        (errs, matchers) = partitionEithers (parsePathMatcher <$> unparsedMatchers)
    return $
        if null errs
            then (Nothing, matchers)
            else (Just $ T.unlines errs, matchers)

mkUnparsedMatcher :: String -> String -> Maybe UnparsedPathMatcher
mkUnparsedMatcher matcherName matcherValue =
    match "PACKAGE_PATH" PackagePath
        <|> match "MOVIE_PATH" MoviePath
        <|> match "EXTRA_PATH" ExtraPath
        <|> match "PACKAGE_POSTER_PATH" PackagePosterPath
        <|> match "PACKAGE_BANNER_PATH" PackageBannerPath
        <|> match "FILE_IGNORE" IgnorePath
  where
    match key matcherType =
        if key == matcherName || (key <> "_") `isPrefixOf` matcherName
            then
                Just $
                    PathMatcher_ matcherName matcherType (T.pack matcherValue)
            else Nothing

parsePathMatcher :: UnparsedPathMatcher -> Either T.Text ParsedPathMatcher
parsePathMatcher p =
    first
        (T.pack . errorBundlePretty)
        (runParser parsePathMatcherExpr p.sourceEnvVar p.expression)
        <&> (\expression -> p{expression})

parsePathMatcherExpr :: Parsec Void T.Text PathMatcherExpr
parsePathMatcherExpr = undefined
