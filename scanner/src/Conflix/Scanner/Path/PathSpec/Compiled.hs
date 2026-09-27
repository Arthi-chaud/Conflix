module Conflix.Scanner.Path.PathSpec.Compiled (
    CompiledPathSpec (..),
    compilePathSpec,
    runPathSpec,
) where

import Conflix.Api.Client.Requests.Image (ImageType (..))
import Conflix.Scanner.Metadata as M
import Conflix.Scanner.Path.Internal
import Conflix.Scanner.Path.PathSpec.Assembled
import Conflix.Scanner.Path.PathSpec.Type
import Control.Applicative
import Control.Monad
import Control.Monad.State
import qualified Data.ByteString.Char8 as BS
import Data.Maybe
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import Data.Time (UTCTime (UTCTime))
import Data.Time.Calendar.OrdinalDate (fromOrdinalDate)
import Data.Word
import Lens.Micro
import Lens.Micro.Mtl
import Text.Read (readMaybe)
import Text.Regex.PCRE.Heavy (Regex, compileM, scan)

data CompiledPathSpec = CompiledPathSpec
    { pathSpec :: AssembledPathSpec
    , regex :: Regex
    , metadataGroups :: [PathSpecMetadata]
    }

compilePathSpec :: AssembledPathSpec -> Maybe CompiledPathSpec
compilePathSpec pathSpec = do
    let (strRegex, metadataGroups) = runState (toRegex pathSpec.ast) []
    regex <- either (const Nothing) Just $ compileM (strRegex <> extensionRegex) []
    pure $ CompiledPathSpec{..}

runPathSpec :: Path -> CompiledPathSpec -> Maybe PartialMetadata
runPathSpec path pathSpec = case scan pathSpec.regex path of
    ((_, groups) : _) ->
        pure $
            foldr
                (uncurry applyRegexMatch)
                initState
                (filter (not . T.null . snd) $ zip pathSpec.metadataGroups groups)
      where
        initState = case pathSpec.pathSpec.type_ of
            MoviePath -> Movie (mempty & filePath ?~ path)
            ExtraPath -> Extra (mempty & filePath ?~ path)
            PackageBannerPath -> Image $ ImageMetadataF mempty (Just path) Banner
            PackagePosterPath -> Image $ ImageMetadataF mempty (Just path) Poster
            ArtistAvatarPath -> Avatar (mempty & filePath ?~ path)
    _ -> Nothing

extensionRegex :: BS.ByteString
extensionRegex = "\\.[[:alnum:]]+$"

toRegex :: PathSpecAst -> State [PathSpecMetadata] BS.ByteString
toRegex = \case
    Optional a -> do
        strA <- toRegex a
        pure $ "(?:" <> strA <> ")?"
    And a b -> liftA2 (<>) (toRegex a) (toRegex b)
    DirSlash -> pure "[\\\\\\/]"
    Literal s -> pure $ T.encodeUtf8 $ escapeLiteral s
    Metadata m -> do
        modify (++ [m])
        pure $ "(?<" <> BS.pack (show m) <> ">" <> metadataGroup m <> ")"
    LibraryRoot -> pure "^"

escapeLiteral :: T.Text -> T.Text
escapeLiteral =
    T.concatMap
        ( \c ->
            if c `elem` ['(', ')', '[', ']', '{', '}', '.', '/', '\\', '*', '?', '+', '^', '$', '|']
                then T.pack ['\\', c]
                else T.singleton c
        )

metadataGroup :: PathSpecMetadata -> BS.ByteString
metadataGroup = \case
    PackageYear -> "\\d{4}"
    MovieYear -> "\\d{4}"
    ExtraIndex -> "\\d+"
    _ -> "[[:alnum:]]+(?:\\s[[:alnum:]]+)*"

applyRegexMatch :: PathSpecMetadata -> T.Text -> PartialMetadata -> PartialMetadata
applyRegexMatch m groupStr metadata =
    metadata &~ case m of
        PackageName -> package . name ?= groupStr
        ExtraName -> extra . name ?= groupStr
        MovieName -> do
            movie . name ?= groupStr
            package . name ?|= groupStr
        PackageArtist -> do
            package . artistName ?= groupStr
            movie . artistName ?|= groupStr
            extra . artistName ?|= groupStr
        MovieArtist -> do
            movie . artistName ?= groupStr
            package . artistName ?|= groupStr
        ExtraArtist -> do
            extra . artistName ?= groupStr
            package . artistName ?|= groupStr
        AvatarArtist -> do
            avatar . artistName ?= groupStr
        PackageYear -> do
            -- NOTE: If parsing year fails, it might overwrite a previously set value
            package . releaseDate ?= readYear
        MovieYear -> do
            let packageDate = join (metadata ^. package . releaseDate)
            package . releaseDate ?= (readYear <|> packageDate)
        ExtraIndex -> do
            -- NOTE: If parsing year fails, it might overwrite a previously set value
            extra . index ?= readIndex
        ExtraType ->
            extra . M.type_ ?= case groupStr of
                "trailer" -> Trailer
                "interview" -> Interview
                "behindthescenes" -> BehindTheScenes
                "musicvideo" -> MusicVideo
                "alternativeview" -> AlternateView
                "backdrops" -> Backdrops
                "performance" -> Performance
                _ -> OtherExtra
  where
    readYear = yearToUTCTime <$> readMaybe (T.unpack groupStr)
    readIndex = readMaybe (T.unpack groupStr)

-- | Sets value if it hasn't been set previously
(?|=) :: (MonadState s m) => ASetter' s (Maybe b) -> b -> m ()
l ?|= v = l %= Just . fromMaybe v

infix 4 ?|=

yearToUTCTime :: Word32 -> UTCTime
yearToUTCTime year = UTCTime (fromOrdinalDate (fromIntegral year) 1) (toEnum 0)
