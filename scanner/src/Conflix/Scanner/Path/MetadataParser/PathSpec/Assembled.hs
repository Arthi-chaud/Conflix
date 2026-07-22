module Conflix.Scanner.Path.MetadataParser.PathSpec.Assembled (
    AssembledPathSpec,
    assemblePathSpecs,
) where

import Conflix.Scanner.Path.MetadataParser.PathSpec.Type
import Data.List (sortOn)

type AssembledPathSpec = PathSpec_ FilePathSpecType

-- | The returned parsers are ordered by probability of file type
assemblePathSpecs :: [PathSpec] -> [AssembledPathSpec]
assemblePathSpecs parsers = movieMatchers ++ extraMatchers ++ posterMatchers ++ artistPosterMatchers ++ bannerMatchers
  where
    bannerMatchers = concatPathSpecs parsers [Directory PackagePath, File PackageBannerPath]
    posterMatchers = concatPathSpecs parsers [Directory PackagePath, File PackagePosterPath]
    artistPosterMatchers = concatPathSpecs parsers [File ArtistAvatarPath]
    extraMatchers = concatPathSpecs parsers [Directory PackagePath, File ExtraPath]
    movieMatchers =
        concatPathSpecs parsers [File MoviePath]
            ++ concatPathSpecs parsers [Directory PackagePath, File MoviePath]

concatPathSpecs ::
    -- | The list of parsers
    [PathSpec] ->
    -- | The list of types, says what the order of the parser, using their type
    [PathSpecType] ->
    [AssembledPathSpec]
concatPathSpecs parsers tys = concatPathSpecs_ parsers tys 0

concatPathSpecs_ :: [PathSpec] -> [PathSpecType] -> Int -> [AssembledPathSpec]
concatPathSpecs_ _ [] _ = []
concatPathSpecs_ parsers (ty : tys) i = do
    let tyPathSpecs = concatPathSpecs_ parsers tys (i + 1)
    tyPathSpec <- sort_ $ filter (\p -> p.type_ == ty) parsers
    case (tyPathSpecs, tyPathSpec.type_) of
        ([], Directory _) -> error "The last path spec cannot be one of a directory"
        ([], File ty') -> [PathSpec_{envVar = tyPathSpec.envVar, type_ = ty', ast = tyPathSpec.ast}]
        (_, _) -> fmap (\spec -> spec{ast = tyPathSpec.ast `concatWithSlash` spec.ast}) tyPathSpecs
  where
    sort_ =
        if i == 0
            then sortOn (not . startsAtLibraryRoot . (.ast))
            else filter (not . startsAtLibraryRoot . (.ast))

startsAtLibraryRoot :: PathSpecAst -> Bool
startsAtLibraryRoot = \case
    (And LibraryRoot _) -> True
    _ -> False

concatWithSlash :: PathSpecAst -> PathSpecAst -> PathSpecAst
concatWithSlash DirSlash DirSlash = DirSlash
concatWithSlash DirSlash b = DirSlash <> removeLeadingSlash b
concatWithSlash a DirSlash = removeTrailingSlash a <> DirSlash
concatWithSlash a b = removeTrailingSlash a <> DirSlash <> removeLeadingSlash b

removeTrailingSlash :: PathSpecAst -> PathSpecAst
removeTrailingSlash = \case
    And left DirSlash -> left
    And left right -> And left (removeTrailingSlash right)
    node -> node
removeLeadingSlash :: PathSpecAst -> PathSpecAst
removeLeadingSlash = \case
    And DirSlash right -> right
    And left right -> And (removeLeadingSlash left) right
    node -> node
