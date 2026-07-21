module Conflix.Scanner.Path.MetadataParser.Assemble (assemblePathSpecs) where

import Conflix.Scanner.Path.MetadataParser.PathSpec.Type
import Data.List (sortOn)

-- TODO: Add slash between if needed

-- | The returned parsers are ordered by probability of file type
assemblePathSpecs :: [PathSpec] -> [PathSpecAst]
assemblePathSpecs parsers = movieMatchers ++ extraMatchers ++ posterMatchers ++ artistPosterMatchers ++ bannerMatchers
  where
    bannerMatchers = concatPathSpecs parsers [PackagePath, PackageBannerPath]
    posterMatchers = concatPathSpecs parsers [PackagePath, PackagePosterPath]
    artistPosterMatchers = concatPathSpecs parsers [ArtistImagePath]
    extraMatchers = concatPathSpecs parsers [PackagePath, ExtraPath]
    movieMatchers = concatPathSpecs parsers [MoviePath] ++ concatPathSpecs parsers [PackagePath, MoviePath]

concatPathSpecs ::
    -- | The list of parsers
    [PathSpec] ->
    -- | The list of types, says what the order of the parser, using their type
    [PathSpecType] ->
    [PathSpecAst]
concatPathSpecs parsers tys = concatPathSpecs_ parsers tys 0

concatPathSpecs_ :: [PathSpec] -> [PathSpecType] -> Int -> [PathSpecAst]
concatPathSpecs_ _ [] _ = []
concatPathSpecs_ parsers (ty : tys) i = do
    let tyPathSpecs = concatPathSpecs_ parsers tys (i + 1)
    tyPathSpec <- sort_ $ filter (\p -> p.type_ == ty) parsers
    fmap (tyPathSpec.ast <>) tyPathSpecs
  where
    sort_ =
        if i == 0
            then sortOn (not . startsAtLibraryRoot . (.ast))
            else filter (not . startsAtLibraryRoot . (.ast))

startsAtLibraryRoot :: PathSpecAst -> Bool
startsAtLibraryRoot = \case
    (And LibraryRoot _) -> True
    _ -> False
