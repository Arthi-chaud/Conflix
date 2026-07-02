module Conflix.Api.Models.Internal.Utils (
    toSnakeCase,
    dropPrefix,
    deriveToJSONAndSchemaForRecord,
    deriveFromJSONAndSchemaForRecord,
    deriveToJSONAndSchemaForEnum,
    deriveFromHttpApiDataAndParamSchemaForEnum,
) where

import Conflix.Api.Internal.TH (getConNames)
import Conflix.Api.Models.Includeable
import Control.Monad
import Data.Aeson
import Data.Aeson.Key
import Data.Aeson.TH as Aeson
import Data.Function
import Data.Functor
import Data.List (isPrefixOf)
import Data.Swagger
import qualified Data.Swagger.Schema as Schema
import Language.Haskell.TH
import Language.Haskell.TH.Datatype
import Lens.Micro
import qualified Servant

toSnakeCase :: String -> String
toSnakeCase = camelTo2 '_'

uuidToId :: String -> String
uuidToId "uuid" = "id"
uuidToId s = s

dropPrefix :: String -> String -> String
dropPrefix pfix s = if pfix `isPrefixOf` s then drop (length pfix) s else s

deriveToJSONAndSchemaForRecord :: Name -> String -> DecsQ
deriveToJSONAndSchemaForRecord tyName fieldPrefix = do
    DatatypeInfo
        { datatypeCons = [ConstructorInfo{constructorFields = fsTypes, constructorName = c, constructorVariant = RecordConstructor fsNames}]
        } <-
        reifyDatatype tyName
    let fields =
            zip fsTypes fsNames <&> \(fTy, fName) ->
                ( toSnakeCase $ uuidToId $ dropPrefix fieldPrefix $ nameBase fName
                , case fTy of
                    AppT (ConT n) _ | n == ''Includeable -> False
                    _ -> True
                )
    toJson <- do
        vars <- forM fields $ const $ newName "f"
        instanceD
            (pure [])
            [t|ToJSON $(conT tyName)|]
            [ funD
                'toJSON
                [ clause
                    [conP c (varP <$> vars)]
                    ( normalB $
                        varE 'object
                            `appE` foldl1
                                (\r l -> [|$l <> $r|])
                                ( zip fields vars <&> \((fName, isRequired), var) ->
                                    let body v = [|[fromString $(litE $ stringL fName) .= toJSON $(varE v)]|]
                                     in if not isRequired
                                            then do
                                                f <- newName "included"
                                                [|
                                                    case $(varE var) of
                                                        NotIncluded -> mempty
                                                        Included $(varP f) -> $(body f)
                                                    |]
                                            else body var
                                )
                    )
                    []
                ]
            ]
    schemaInstance <- do
        proxy <- newName "proxy"
        instanceD
            (pure [])
            [t|Schema.ToSchema $(conT tyName)|]
            [ funD
                'Schema.declareNamedSchema
                [ clause
                    [varP proxy]
                    ( normalB
                        [|
                            Schema.genericDeclareNamedSchema
                                Schema.defaultSchemaOptions{Schema.fieldLabelModifier = toSnakeCase . uuidToId . dropPrefix $(litE $ stringL fieldPrefix)}
                                $(varE proxy)
                            |]
                    )
                    []
                ]
            ]
    return [schemaInstance, toJson]

deriveToJSONAndSchemaForEnum :: Name -> DecsQ
deriveToJSONAndSchemaForEnum tyName = do
    toJson <- deriveToJSON defaultOptions{Aeson.constructorTagModifier = toSnakeCase} tyName
    schemaInstance <-
        instanceD
            (pure [])
            [t|Schema.ToSchema $(conT tyName)|]
            [ funD
                'Schema.declareNamedSchema
                [ clause
                    []
                    ( normalB
                        [|
                            Schema.genericDeclareNamedSchema $
                                Schema.defaultSchemaOptions{Schema.constructorTagModifier = toSnakeCase}
                            |]
                    )
                    []
                ]
            ]
    return $ schemaInstance : toJson

deriveFromHttpApiDataAndParamSchemaForEnum :: Name -> [String] -> DecsQ
deriveFromHttpApiDataAndParamSchemaForEnum tyName enumStr = do
    pSchema <-
        [d|
            instance ToParamSchema $(conT tyName) where
                toParamSchema _ =
                    mempty
                        & ( type_
                                ?~ SwaggerString
                          )
                        & ( enum_
                                ?~ $(listE $ litE . stringL <$> enumStr)
                          )
            |]
    cons <- getConNames tyName
    let parser n e =
            caseE
                (varE n)
                ( ( (cons `zip` enumStr) <&> \(con, str) ->
                        match
                            (litP $ stringL str)
                            (normalB [|pure $(conE con)|])
                            []
                  )
                    ++ [match wildP (normalB [|$e "Unknown value"|]) []]
                )

    fromJson <-
        instanceD
            (pure [])
            [t|FromJSON $(conT tyName)|]
            [ funD
                'parseJSON
                [ clause
                    []
                    ( normalB $
                        lamCaseE
                            [ let varName = mkName "a" in match (conP 'String [varP varName]) (normalB $ parser varName [|fail|]) []
                            , match wildP (normalB [|fail "Expected a string"|]) []
                            ]
                    )
                    []
                ]
            ]
    httpDataParser <-
        instanceD
            (pure [])
            [t|Servant.FromHttpApiData $(conT tyName)|]
            [ funD
                'Servant.parseQueryParam
                [ let argName = mkName "a"
                   in clause
                        [varP argName]
                        (normalB $ parser argName [|Left|])
                        []
                ]
            ]
    return $ httpDataParser : fromJson : pSchema

deriveFromJSONAndSchemaForRecord :: Name -> String -> DecsQ
deriveFromJSONAndSchemaForRecord tyName fieldPrefix = do
    fromJson <- deriveFromJSON defaultOptions{Aeson.fieldLabelModifier = toSnakeCase . uuidToId . dropPrefix fieldPrefix} tyName
    schemaInstance <- do
        proxy <- newName "proxy"
        instanceD
            (pure [])
            [t|Schema.ToSchema $(conT tyName)|]
            [ funD
                'Schema.declareNamedSchema
                [ clause
                    [varP proxy]
                    ( normalB
                        [|
                            Schema.genericDeclareNamedSchema
                                Schema.defaultSchemaOptions{Schema.fieldLabelModifier = toSnakeCase . uuidToId . dropPrefix $(litE $ stringL fieldPrefix)}
                                $(varE proxy)
                            |]
                    )
                    []
                ]
            ]
    return $ schemaInstance : fromJson
