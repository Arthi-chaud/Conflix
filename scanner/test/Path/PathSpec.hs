module Path.PathSpec (spec) where

import Conflix.Scanner.Metadata
import Conflix.Scanner.Path
import Conflix.Scanner.Path.PathSpec.Compiled (compilePathSpec)
import Conflix.Scanner.Path.PathSpec.Parser (parsePathSpecAst)
import Conflix.Scanner.Path.PathSpec.Type
import Control.Monad
import Data.Functor
import qualified Data.Text as T
import Data.Time (UTCTime (utctDay))
import Data.Time.Calendar.OrdinalDate
import Lens.Micro
import Test.Hspec

spec :: Spec
spec =
    beforeAll parsePathSpecs $
        describe "Parse metadata from path" $ do
            describe "Movies" $ do
                it "Artist - Movie" $ \specs -> do
                    res <- doParseMetadata specs "Madonna - The Girlie Show"
                    (res ^. movie . artistName) `shouldBe` Just "Madonna"
                    (res ^. package . artistName) `shouldBe` Just "Madonna"
                    (res ^. package . name) `shouldBe` Just "The Girlie Show"

                it "Artist - Movie (Year)" $ \specs -> do
                    res <- doParseMetadata specs "Madonna - The Girlie Show (1995)"
                    (res ^. package . name) `shouldBe` Just "The Girlie Show"
                    (toYear <$> res ^. package . releaseDate) `shouldBe` Just 1995

            describe "Extras" $ do
                it "Artist/Package/Index - Name" $ \specs -> do
                    res <- doParseMetadata specs "Madonna/The Video Collection/01 Ray of Light.mp4"
                    (res ^. extra . artistName) `shouldBe` Just "Madonna"
                    (res ^. extra . name) `shouldBe` Just "Ray of Light"
                    let extra_ = (res ^. extra) in extra_._index `shouldBe` Just 1
                    (res ^. package . artistName) `shouldBe` Just "Madonna"
                    (res ^. package . name) `shouldBe` Just "The Video Collection"

            describe "Avatars" $ do
                it "Artist/image" $ \specs -> do
                    res <- doParseMetadata specs "Madonna/artist.mp4"
                    (res ^. avatar . artistName) `shouldBe` Just "Madonna"
  where
    doParseMetadata specs str =
        maybe
            (fail "didn't match any regex")
            pure
            (parseMetadata specs str)
    pathSpecs =
        [ (MoviePath, "<LibraryRoot>/<MovieArtist> - <MovieName>( \\(<MovieYear>\\))?")
        , (ExtraPath, "<PackageArtist>/<PackageName>/(<ExtraIndex> )?<ExtraName>")
        , (ArtistAvatarPath, "<LibraryRoot>/<AvatarArtist>/artist")
        ]
    parsePathSpecs = do
        parsedAsts <-
            either (fail . T.unpack) pure $
                pathSpecs `forM` \(ty, strSpec) -> parsePathSpecAst "" strSpec (File ty)
        let assembled =
                zip parsedAsts pathSpecs
                    <&> (\(ast, (ty, _)) -> PathSpec_ "" ty ast)
        forM assembled $ maybe (fail "invalid regex") pure . compilePathSpec
    toYear = fst . toOrdinalDate . utctDay
