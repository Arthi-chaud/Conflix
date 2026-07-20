module Conflix.Scanner.Path.GlobMatcher (
    GlobMatcher (envVar, type_, pattern_),
    GlobMatcherType (..),
    mkGlobMatcher,
    parseGlobMatcher,
) where

import Conflix.Scanner.Path.Internal (EnvVarName)
import qualified Data.Text as T
import qualified System.FilePath.Glob as Glob
import Text.Printf (printf)

parseGlobMatcher :: EnvVarName -> T.Text -> Either T.Text Glob.Pattern
parseGlobMatcher envVar globStr = case Glob.tryCompileWith Glob.compDefault (T.unpack globStr) of
    Right patt -> Right patt
    Left errStr ->
        Left $
            T.pack $
                printf "An error occured when parsing %s glob: %s" envVar errStr

data GlobMatcherType = IgnorePath deriving stock (Eq, Show)

data GlobMatcher = GlobMatcher
    { envVar :: EnvVarName
    , type_ :: GlobMatcherType
    , pattern_ :: Glob.Pattern
    }

mkGlobMatcher :: EnvVarName -> GlobMatcherType -> Glob.Pattern -> GlobMatcher
mkGlobMatcher = GlobMatcher
