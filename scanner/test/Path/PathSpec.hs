module Path.PathSpec (spec) where

import Conflix.Scanner.Metadata
import Conflix.Scanner.Path
import Conflix.Scanner.Path.PathSpec.Assembled
import Conflix.Scanner.Path.PathSpec.Compiled (compilePathSpec)
import Conflix.Scanner.Path.PathSpec.Parser (parsePathSpecAst)
import Conflix.Scanner.Path.PathSpec.Type
import Control.Monad
import Data.Functor
import qualified Data.Text as T
import Data.Time.Calendar
import Lens.Micro
import Test.Hspec

spec :: Spec
spec =
    beforeAll parsePathSpecs $
        describe "Parse metadata from path" $ do
            describe "Movies" $ do
                it "Artist - Movie" $ \specs -> do
                    res <- doParseMetadata specs "Madonna - The Girlie Show.mkv"
                    (res ^? movie . artistName) `shouldBe` Just "Madonna"
                    (res ^? package' . artistName) `shouldBe` Just "Madonna"
                    (res ^? package' . name) `shouldBe` Just "The Girlie Show"
                it "Artist - Movie (Year)" $ \specs -> do
                    res <- doParseMetadata specs "Madonna - The Girlie Show (1995).mkv"
                    (res ^? package' . name) `shouldBe` Just "The Girlie Show"
                    (fmap (fmap toYear) <$> res ^? package' . releaseDate) `shouldBe` Just (pure $ Just 1995)

            describe "Extras" $ do
                it "Artist/Package/Index - Name-type" $ \specs -> do
                    res <-
                        doParseMetadata
                            specs
                            "The Corrs/Live At Lansdowne Road/01 Breathless (Music Video)-other.mkv"
                    (res ^? package' . artistName) `shouldBe` Just "The Corrs"
                    (res ^? package' . name) `shouldBe` Just "Live At Lansdowne Road"
                    (res ^? extra . artistName) `shouldBe` Just "The Corrs"
                    (res ^? extra . index) `shouldBe` Just (pure $ Just 1)
                    (res ^? extra . Conflix.Scanner.Metadata.type_) `shouldBe` Just (pure OtherExtra)
                    (res ^? extra . name) `shouldBe` Just "Breathless (Music Video)"

            describe "Avatars" $ do
                it "Artist/image" $ \specs -> do
                    res <- doParseMetadata specs "Madonna/artist.jpeg"
                    (res ^? avatar . artistName) `shouldBe` pure "Madonna"
  where
    doParseMetadata specs str =
        maybe
            (fail "didn't match any regex")
            pure
            (parseMetadata specs str)
    pathSpecs =
        [ (File MoviePath, "<LibraryRoot>/<Artist> - <Name>( \\(<Year>\\))?")
        , (File MoviePath, "<MovieName>( \\(<MovieYear>\\))?")
        , (File ExtraPath, "<PackageName>/(<Index> )?<ExtraName>(-<ExtraType>)?")
        , (Directory PackagePath, "<LibraryRoot>/<Artist>")
        , (File ArtistAvatarPath, "<LibraryRoot>/<Artist>/artist")
        ]
    parsePathSpecs = do
        parsedAsts <-
            either (fail . T.unpack) pure $
                pathSpecs `forM` \(ty, strSpec) -> parsePathSpecAst "" strSpec ty
        let assembled =
                assemblePathSpecs $
                    zip parsedAsts pathSpecs
                        <&> (\(ast, (ty, _)) -> PathSpec_ "" ty ast)
        forM assembled $ maybe (fail "invalid regex") pure . compilePathSpec
    toYear date = case toGregorian date of
        (year, _, _) -> year
