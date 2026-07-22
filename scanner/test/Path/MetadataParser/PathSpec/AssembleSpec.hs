module Path.MetadataParser.PathSpec.AssembleSpec (spec) where

import Conflix.Scanner.Path.MetadataParser.PathSpec.Assembled (assemblePathSpecs)
import Conflix.Scanner.Path.MetadataParser.PathSpec.Parser
import Conflix.Scanner.Path.MetadataParser.PathSpec.Type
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
    assembledPathAsts = toList . (.ast) <$> assemblePathSpecs pathSpecs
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
