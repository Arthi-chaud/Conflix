module Conflix.Api.Db.Models.Internal.TH (makeDBEnum) where

import Control.Monad
import Data.Functor ((<&>))
import qualified Data.Text as T
import Language.Haskell.TH
import Rel8 hiding (Name)

-- | Generates instances of 'DBEnum' and 'DBType' for the given enum type
makeDBEnum ::
    -- | The Name of the enum ADT
    Name ->
    -- | The name of the type in the db
    String ->
    -- | Map of enum values to their string representation in the db
    [String] ->
    DecsQ
makeDBEnum adtTyName dbTyName strVals = do
    conNames <- getConNames adtTyName
    let pairs = zip conNames strVals
    dbTypeInstance <- makeDBTypeInstance adtTyName pairs
    dbEnumInstance <- makeDBEnumInstance adtTyName dbTyName pairs
    return [dbTypeInstance, dbEnumInstance]

makeDBTypeInstance :: Name -> [(Name, String)] -> DecQ
makeDBTypeInstance adtTyName pairs = instanceD (pure []) [t|DBType $(conT adtTyName)|] [body]
  where
    printerE = lamCaseE $ pairs <&> (\(enumVal, enumStr) -> match (conP enumVal []) (normalB (litE $ stringL enumStr)) [])
    parserE = lamCaseE $ (pairs <&> (\(enumVal, enumStr) -> match (litP $ stringL enumStr) (normalB [|Right $(conE enumVal)|]) [])) ++ [parserErrorCase]
    parserErrorCase = let p = mkName "other" in match (varP p) (normalB [|Left $ "Unknown value: " <> T.unpack $(varE p)|]) []

    body = funD 'typeInformation [clause [] (normalB [|parseTypeInformation $parserE $printerE typeInformation|]) []]

makeDBEnumInstance :: Name -> String -> [(Name, String)] -> DecQ
makeDBEnumInstance adtTyName dbTypeName pairs = do
    ty <- [t|DBEnum $(conT adtTyName)|]
    enumValueDec <-
        funD
            'enumValue
            [ clause
                []
                ( normalB $
                    lamCaseE
                        ( pairs <&> \(enumVal, enumStr) ->
                            match (conP enumVal []) (normalB $ litE $ stringL enumStr) []
                        )
                )
                []
            ]
    enumTypeNameDec <- funD 'enumTypeName [clause [] (normalB [|QualifiedName $(litE $ stringL dbTypeName) Nothing|]) []]
    return $ InstanceD Nothing [] ty [enumValueDec, enumTypeNameDec]

getConNames :: Name -> Q [Name]
getConNames tyName = do
    info <- reify tyName
    cons <- case info of
        TyConI (DataD _ _ _ _ cons _) -> pure cons
        _ -> fail "Invalid input: expected type constructor"
    forM cons $ \case
        NormalC n [] -> pure n
        c -> fail $ "Invalid enum constructor" ++ show c
