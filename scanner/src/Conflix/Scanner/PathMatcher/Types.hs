module Conflix.Scanner.PathMatcher.Types (
    UnparsedPathMatcher,
    ParsedPathMatcher,
    PathMatcher_ (..),
    PathMatcherType (..),
    PathMatcherExpr (..),
) where

import qualified Data.Text as T

type UnparsedPathMatcher = PathMatcher_ T.Text

type ParsedPathMatcher = PathMatcher_ PathMatcherExpr

data PathMatcher_ a = PathMatcher_
    { sourceEnvVar :: !String
    , matcherType :: !PathMatcherType
    , expression :: !a
    }

data PathMatcherType
    = IgnorePath
    | PackagePath
    | MoviePath
    | ExtraPath
    | ArtistImagePath
    | PackagePosterPath
    | PackageBannerPath

data PathMatcherExpr
    = Optional !PathMatcherExpr
    | Group !T.Text
    | DirSlash
    | Literal !T.Text
    | And !PathMatcherExpr !PathMatcherExpr
    | Empty
    deriving stock (Eq, Show)

instance Semigroup PathMatcherExpr where
    (<>) = And
instance Monoid PathMatcherExpr where
    mempty = Empty
