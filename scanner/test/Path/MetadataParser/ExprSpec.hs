module Path.MetadataParser.ExprSpec (spec) where

import Conflix.Scanner.Path.MetadataParser
import qualified Data.Text as T
import Test.Hspec

spec :: Spec
spec = describe "Parser" $ do
    describe "Unit" $ do
        it "parses literals" $ do
            test "abc" (Literal "abc")
        it "parses slashes" $ do
            test "a/b" (Literal "a" <> DirSlash <> Literal "b")
        it "parses group" $ do
            test "<MovieArtist>" (CatchGroup MovieArtist)
        it "parses optional" $ do
            test "(<ExtraIndex>)?" (Optional $ CatchGroup ExtraIndex)
        it "parses escaped literals" $ do
            test "\\(A\\)" $ Literal "(" <> Literal "A" <> Literal ")"
    describe "Real examples" $ do
        it "parses package path" $ do
            test "<PackageArtist>/<PackageName>( <PackageYear>)?/" $
                CatchGroup PackageArtist
                    <> DirSlash
                    <> CatchGroup PackageName
                    <> Optional (Literal " " <> CatchGroup PackageYear)
                    <> DirSlash
        it "parses extra path" $ do
            test "Extras/(<ExtraIndex> )?<ExtraName>" $
                Literal "Extras"
                    <> DirSlash
                    <> Optional (CatchGroup ExtraIndex <> Literal " ")
                    <> CatchGroup ExtraName
        it "parses standalone movie path" $ do
            test "<LibraryRoot>/<MovieArtist> - <MovieName>( <MovieYear>)?" $
                LibraryRoot
                    <> CatchGroup MovieArtist
                    <> Literal " - "
                    <> CatchGroup MovieName
                    <> Optional (Literal " " <> CatchGroup MovieYear)
  where
    test str ast = case parseMetadataParserExpr "" str of
        (Right ast') -> ast' `shouldBe` ast
        Left err -> fail $ T.unpack err
