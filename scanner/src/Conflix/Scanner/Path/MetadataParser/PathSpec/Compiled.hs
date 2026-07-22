module Conflix.Scanner.Path.MetadataParser.PathSpec.Compiled (
    CompiledPathSpec (..),
    compilePathSpec,
) where

import Conflix.Scanner.Metadata (PartialMetadata)
import Conflix.Scanner.Path.Internal
import Conflix.Scanner.Path.MetadataParser.PathSpec.Assembled
import Conflix.Scanner.Path.MetadataParser.PathSpec.Type
import Control.Applicative
import Control.Monad (when)
import Control.Monad.State
import Data.Char (isLower)
import Data.Functor
import Data.Void (Void)
import Text.Megaparsec hiding (State)
import Text.Megaparsec.Char (char, string')
import Text.Megaparsec.Char.Lexer (decimal)

type MetadataParser = ParsecT Void Path (State PartialMetadata) ()

data CompiledPathSpec = CompiledPathSpec
    { pathSpec :: AssembledPathSpec
    , parser :: MetadataParser
    }

compilePathSpec :: AssembledPathSpec -> CompiledPathSpec
compilePathSpec pathSpec = CompiledPathSpec pathSpec (toMetadataParser pathSpec.ast)

toMetadataParser :: PathSpecAst -> MetadataParser
toMetadataParser = \case
    Optional a -> try $ toMetadataParser a
    LibraryRoot -> do
        st <- getParserState
        when (unPos st.statePosState.pstateSourcePos.sourceColumn > 0) $
            fail "Not the beginning of input"
    And (Optional a) rest ->
        try (toMetadataParser rest)
            <|> (toMetadataParser a >> toMetadataParser rest)
    And a b -> toMetadataParser a <> toMetadataParser b
    DirSlash -> void (char '/' <|> char '\\')
    Literal s -> void (string' s)
    Metadata m -> case m of
        PackageYear -> do
            year <- decimal
            undefined
        MovieYear -> do
            year <- decimal
            -- TODO: Apply to parent package
            undefined
        ExtraIndex -> do
            index <- decimal
            -- TODO: set index
            undefined
        ExtraType -> do
            sType <- takeWhile1P Nothing isLower
            undefined
        _ -> error "TODO"
