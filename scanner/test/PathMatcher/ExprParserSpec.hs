module PathMatcher.ExprParserSpec (spec) where

import Conflix.Scanner.PathMatcher.ExprParser (parsePathMatcherExpr)
import Conflix.Scanner.PathMatcher.Types
import Test.Hspec
import Text.Megaparsec

spec :: Spec
spec = do
    describe "Unit" $ do
        it "parses literals" $ do
            test "abc" (Literal "abc")
        it "parses slashes" $ do
            test "a/b" (Literal "a" <> DirSlash <> Literal "b")
        it "parses group" $ do
            test "<ArtistName>" (Group "ArtistName")
        it "parses optional" $ do
            test "(<Index>)?" (Optional $ Group "Index")
        it "parses escaped literals" $ do
            test "\\(A\\)" $ Literal "(" <> Literal "A" <> Literal ")"
    describe "Real examples" $ do
        it "parses package path" $ do
            test "<ArtistName>/<PackageName>( <PackageYear>)?/" $
                Group "ArtistName"
                    <> DirSlash
                    <> Group "PackageName"
                    <> Optional (Literal " " <> Group "PackageYear")
                    <> DirSlash
        it "parses extra path" $ do
            test "Extras/(<Index> )?<ExtraName>" $
                Literal "Extras"
                    <> DirSlash
                    <> Optional (Group "Index" <> Literal " ")
                    <> Group "ExtraName"
  where
    test str ast = case runParser parsePathMatcherExpr "" str of
        (Right ast') -> ast' `shouldBe` ast
        Left err -> fail $ errorBundlePretty err
