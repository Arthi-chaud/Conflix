module Conflix.Scanner.Metadata.TH (makeMetadataLens) where

import Data.Char
import Data.List (stripPrefix)
import Data.Maybe
import Language.Haskell.TH
import Lens.Micro
import Lens.Micro.TH

makeMetadataLens :: Name -> DecsQ
makeMetadataLens = makeLensesWith (camelCaseFields & lensField .~ classUnderscoreNoPrefixNamer)
  where
    classUnderscoreNoPrefixNamer _ _ field = maybeToList $ do
        fieldUnprefixed <- stripPrefix "_" (nameBase field)
        let className = "Has" ++ overHead toUpper fieldUnprefixed
            methodName = fieldUnprefixed
        return (MethodName (mkName className) (mkName methodName))
    overHead :: (a -> a) -> [a] -> [a]
    overHead _ [] = []
    overHead f (x : xs) = f x : xs
