module Path.MetadataParser.PathSpec.ParserSpec (spec) where

import Conflix.Scanner.Path.MetadataParser
import Conflix.Scanner.Path.MetadataParser.PathSpec.Type
import qualified Data.Text as T
import Test.Hspec

spec :: Spec
spec = do
    describe "Unit" $ do
        it "parses literals" $ do
            test_ "abc" (Literal "abc")
        it "parses slashes" $ do
            test_ "a/b" (Literal "a" <> DirSlash <> Literal "b")
        it "parses group" $ do
            test_ "<MovieArtist>" (Metadata MovieArtist)
        it "parses optional" $ do
            test_ "(<ExtraIndex>)?" (Optional $ Metadata ExtraIndex)
        it "parses escaped literals" $ do
            test_ "\\(A\\)" $ Literal "(" <> Literal "A" <> Literal ")"
    describe "Real examples" $ do
        it "parses package path" $ do
            test "<PackageArtist>/<PackageName>( <PackageYear>)?/" (Directory PackagePath) $
                Metadata PackageArtist
                    <> DirSlash
                    <> Metadata PackageName
                    <> Optional (Literal " " <> Metadata PackageYear)
                    <> DirSlash
        it "parses extra path" $ do
            test "Extras/(<ExtraIndex> )?<ExtraName>" (File ExtraPath) $
                Literal "Extras"
                    <> DirSlash
                    <> Optional (Metadata ExtraIndex <> Literal " ")
                    <> Metadata ExtraName
        it "parses standalone movie path, with ambiguous tags" $ do
            test "<LibraryRoot>/<Artist> - <Title>( <Year>)?" (File MoviePath) $
                LibraryRoot
                    <> Metadata MovieArtist
                    <> Literal " - "
                    <> Metadata MovieName
                    <> Optional (Literal " " <> Metadata MovieYear)
        it "parses avatar path, with ambiguous tag" $ do
            test "<LibraryRoot>/<Artist>/banner" (File ArtistAvatarPath) $
                LibraryRoot
                    <> Metadata AvatarArtist
                    <> DirSlash
                    <> Literal "banner"
  where
    test_ str = test str (File MoviePath)
    test str ty ast = case parsePathSpecAst "" str ty of
        (Right ast') -> ast' `shouldBe` ast
        Left err -> fail $ T.unpack err
