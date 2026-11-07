module Path.PathSpec.AssembleSpec (spec) where

import Conflix.Scanner.Path.PathSpec.Assembled (assemblePathSpecs)
import Conflix.Scanner.Path.PathSpec.Parser
import Conflix.Scanner.Path.PathSpec.Type
import Control.Monad
import Data.Either (fromRight)
import Test.Hspec

spec :: Spec
spec = do
    describe "Package Images" $ do
        it "has banner path spec" $ do
            pathSpecExists "<PackageArtist>/<PackageName>/banner"
            pathSpecExists "<PackageArtist> - <PackageName>/banner"
        it "has poster path spec" $ do
            pathSpecExists "<PackageArtist>/<PackageName>/poster"
            pathSpecExists "<PackageArtist> - <PackageName>/banner"
    describe "Movies" $ do
        it "has standalone movie path" $ do
            pathSpecExists "<LibraryRoot>/<MovieArtist> - <MovieName>"
        it "has movie path in package" $ do
            pathSpecExists "<PackageArtist>/<PackageName>/<MovieName>"
            pathSpecExists "<PackageArtist> - <PackageName>/<MovieName>"
        it "does not assemble standalone movie path with package" $ do
            pathSpecDoesNotExist "<PackageArtist> - <PackageName>/<LibraryRoot>/<MovieArtist> - <MovieName>"
    describe "Extras" $ do
        it "has extra path spec" $ do
            pathSpecExists "<PackageArtist>/<PackageName>/(<ExtraIndex> )?<ExtraName>(-<ExtraType>)?"
    describe "Ordering" $ do
        it "should order root-anchered paths first" $ do
            let specs =
                    assemblePathAsts
                        [ mkPathSpec_ (File MoviePath) "<LibraryRoot>/<MovieArtist> - <MovieName>"
                        , mkPathSpec_ (Directory PackagePath) "<LibraryRoot>/<PackageArtist> - <PackageName>"
                        , mkPathSpec_ (File MoviePath) "<MovieArtist> - <MovieName>( <MovieYear>)?"
                        , mkPathSpec_ (File ExtraPath) "<ExtraName>-<ExtraType>"
                        , mkPathSpec_ (File PackagePosterPath) "poster"
                        ]

            let assertAtPos idx str = do
                    ast <- parseAst str
                    let expected = specs !! idx
                    when (expected /= ast) $ do
                        print expected
                        print ast
                        specs !! idx `shouldBe` ast
            length specs `shouldBe` 5
            assertAtPos 0 "<LibraryRoot>/<PackageArtist> - <PackageName>/poster"
            assertAtPos 1 "<LibraryRoot>/<PackageArtist> - <PackageName>/<MovieArtist> - <MovieName>( <MovieYear>)?"
            assertAtPos 2 "<LibraryRoot>/<MovieArtist> - <MovieName>"
            assertAtPos 3 "<MovieArtist> - <MovieName>( <MovieYear>)?"
            assertAtPos 4 "<LibraryRoot>/<PackageArtist> - <PackageName>/<ExtraName>-<ExtraType>"
  where
    parseAst str = case parsePathSpecAst "" str (File MoviePath) of
        Left err -> fail $ show err
        Right ast -> return $ toList ast
    pathSpecExists str = do
        ast <- parseAst str
        unless (ast `elem` assembledPathAsts) $ do
            print ast
            print assembledPathAsts
            expectationFailure "Path spec not found"
    pathSpecDoesNotExist str = do
        ast <- parseAst str
        when (ast `elem` assembledPathAsts) $ do
            expectationFailure "Path spec was found"
    assembledPathAsts = assemblePathAsts pathSpecs
    assemblePathAsts ps = toList . (.ast) <$> assemblePathSpecs ps
    toList = \case
        And a b -> toList a ++ toList b
        node -> [node]
    pathSpecs =
        [ mkPathSpec_ (Directory PackagePath) "<PackageArtist>/<PackageName>"
        , mkPathSpec_ (Directory PackagePath) "<PackageArtist> - <PackageName>"
        , mkPathSpec_ (File MoviePath) "<MovieName>"
        , mkPathSpec_ (File MoviePath) "<LibraryRoot>/<MovieArtist> - <MovieName>"
        , mkPathSpec_ (File ExtraPath) "(<ExtraIndex> )?<ExtraName>(-<ExtraType>)?"
        , mkPathSpec_ (File ArtistAvatarPath) "<AvatarArtist>/avatar"
        , mkPathSpec_ (File PackageBannerPath) "banner"
        , mkPathSpec_ (File PackagePosterPath) "poster"
        ]
    mkPathSpec_ ty txt =
        PathSpec_
            ""
            ty
            (fromRight (error "couldnt parse pathspec") (parsePathSpecAst "" txt ty))
