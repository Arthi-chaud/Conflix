module Conflix.Scanner.Path.MetadataParser.PathSpec.Compiled (
    CompiledPathSpec (..),
    compilePathSpec,
    runPathSpec,
) where

import Conflix.Scanner.Metadata as M
import Conflix.Scanner.Path.Internal
import Conflix.Scanner.Path.MetadataParser.PathSpec.Assembled
import Conflix.Scanner.Path.MetadataParser.PathSpec.Type
import Control.Applicative
import Control.Monad (when)
import Control.Monad.State
import Data.Char
import Data.Functor
import Data.Maybe
import qualified Data.Text as T
import Data.Time (UTCTime (UTCTime))
import Data.Time.Calendar.OrdinalDate (fromOrdinalDate)
import Data.Void (Void)
import Data.Word
import Lens.Micro
import Lens.Micro.Mtl
import Text.Megaparsec hiding (State)
import Text.Megaparsec.Char (char, string')
import Text.Megaparsec.Char.Lexer (decimal)

type Parser = ParsecT Void Path (State PartialMetadata)
type MetadataParser = Parser ()

data CompiledPathSpec = CompiledPathSpec
    { pathSpec :: AssembledPathSpec
    , parser :: MetadataParser
    }

compilePathSpec :: AssembledPathSpec -> CompiledPathSpec
compilePathSpec pathSpec = CompiledPathSpec pathSpec (toMetadataParser pathSpec.ast)

runPathSpec :: Path -> CompiledPathSpec -> Maybe PartialMetadata
runPathSpec fp pathSpec = case runState (runParserT pathSpec.parser "" fp) initState of
    (Left _, _) -> Nothing
    (Right (), m) -> Just m
  where
    initState = case pathSpec.pathSpec.type_ of
        MoviePath -> Movie mempty
        ExtraPath -> Extra mempty
        PackageBannerPath -> Image $ ImageMetadataF mempty Nothing Banner
        PackagePosterPath -> Image $ ImageMetadataF mempty Nothing Poster
        ArtistAvatarPath -> Avatar mempty

toMetadataParser :: PathSpecAst -> MetadataParser
toMetadataParser = \case
    Optional a -> void $ optional . try $ toMetadataParser a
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
        PackageName ->
            package . name <?~ resourceName
        MovieName -> do
            mName <- resourceName
            movie . name ?= mName
            package . name ?|= mName
        ExtraName ->
            extra . name <?~ resourceName
        PackageArtist ->
            package . artistName <?~ resourceName
        MovieArtist -> do
            mName <- resourceName
            movie . artistName ?= mName
            package . artistName ?|= mName
        ExtraArtist -> do
            eName <- resourceName
            extra . artistName ?= eName
            package . artistName ?|= eName
        AvatarArtist ->
            avatar . artistName <?~ resourceName
        PackageYear -> do
            year <- decimal
            package . releaseDate ?= yearToUTCTime year
        MovieYear -> do
            year <- decimal
            package . releaseDate ?|= yearToUTCTime year
        ExtraIndex -> do
            idx <- decimal
            extra . index ?= idx
        ExtraType -> do
            extra . M.type_ <?~ do
                (Trailer <$ string' "trailer")
                    <|> Interview <$ string' "interview"
                    <|> BehindTheScenes <$ string' "behindthescenes"
                    <|> MusicVideo <$ string' "musicvideo"
                    <|> AlternateView <$ string' "alternativeview"
                    <|> Backdrops <$ string' "backdrops"
                    <|> Performance <$ string' "performance"
                    <|> OtherExtra <$ takeWhile1P Nothing isAlpha

-- | Like '(?=)' but the rhs operand is monadic (so like '(<~)')
(<?~) :: (MonadState s m) => ASetter s s a (Maybe b) -> m b -> m ()
l <?~ m = do
    res <- m
    l ?= res

infix 4 <?~

-- | Sets value if it hasn't been set previously
(?|=) :: (MonadState s m) => ASetter s s (Maybe b) (Maybe b) -> b -> m ()
l ?|= v = l %= Just . fromMaybe v

infix 4 ?|=

resourceName :: Parser T.Text
resourceName = takeWhile1P Nothing (`notElem` ['\\', '/'])

yearToUTCTime :: Word32 -> UTCTime
yearToUTCTime year = UTCTime (fromOrdinalDate (fromIntegral year) 1) (toEnum 0)
