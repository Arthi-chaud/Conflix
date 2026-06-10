module Conflix.Api.Internal.TH (getConNames) where

import Control.Monad
import Language.Haskell.TH

getConNames :: Name -> Q [Name]
getConNames tyName = do
    info <- reify tyName
    cons <- case info of
        TyConI (DataD _ _ _ _ cons _) -> pure cons
        _ -> fail "Invalid input: expected type constructor"
    forM cons $ \case
        NormalC n [] -> pure n
        c -> fail $ "Invalid enum constructor" ++ show c
