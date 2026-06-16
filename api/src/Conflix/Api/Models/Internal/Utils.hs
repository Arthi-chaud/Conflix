module Conflix.Api.Models.Internal.Utils (
    toSnakeCase,
    dropPrefix,
    deriveToJSONAndSchemaForRecord,
    deriveToJSONAndSchemaForEnum,
    deriveFromHttpApiDataAndParamSchemaForEnum,
) where

import Conflix.Api.Internal.TH (getConNames)
import Conflix.Api.Models.Includeable
import Control.Monad
import Data.Aeson
import Data.Aeson.Key
import Data.Aeson.TH
import Data.Functor
import Data.Swagger.ParamSchema (ToParamSchema, toParamSchema)
import qualified Data.Swagger.Schema as Schema
import Language.Haskell.TH
import Language.Haskell.TH.Datatype
import qualified Servant

toSnakeCase :: String -> String
toSnakeCase = camelTo2 '_'

dropPrefix :: String -> String -> String
dropPrefix = drop . length

deriveToJSONAndSchemaForRecord :: Name -> String -> DecsQ
deriveToJSONAndSchemaForRecord tyName fieldPrefix = do
    -- toJson <- deriveJSON defaultOptions{fieldLabelModifier = toSnakeCase . dropPrefix fieldPrefix} tyName
    toJson <- do
        DatatypeInfo{datatypeCons = [ConstructorInfo{constructorFields = fsTypes, constructorName = c, constructorVariant = RecordConstructor fsNames}]} <- reifyDatatype tyName
        vars <- forM fsTypes $ const $ newName "f"
        instanceD
            (pure [])
            [t|ToJSON $(conT tyName)|]
            [ funD
                'toJSON
                [ clause
                    [conP c (varP <$> vars)]
                    ( normalB $
                        varE 'object
                            `appE` foldl1 -- TODO: Filter out 'Includeable' fields
                                (\r l -> [|$l <> $r|])
                                ( zip3 fsTypes fsNames vars <&> \(fTy, fName, var) ->
                                    let body v = [|[fromString $(litE $ stringL $ toSnakeCase . dropPrefix fieldPrefix $ nameBase fName) .= toJSON $(varE v)]|]
                                     in case fTy of
                                            AppT (ConT n) _
                                                | n == ''Includeable -> do
                                                    f <- newName "included"
                                                    [|
                                                        case $(varE var) of
                                                            NotIncluded -> mempty
                                                            Included $(varP f) -> $(body f)
                                                        |]
                                            _ -> body var
                                )
                    )
                    []
                ]
            ]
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
                                Schema.defaultSchemaOptions{Schema.fieldLabelModifier = toSnakeCase . dropPrefix $(litE $ stringL fieldPrefix)}
                            |]
                    )
                    []
                ]
            ]
    return $ [schemaInstance, toJson]

deriveToJSONAndSchemaForEnum :: Name -> DecsQ
deriveToJSONAndSchemaForEnum tyName = do
    toJson <- deriveToJSON defaultOptions{constructorTagModifier = toSnakeCase} tyName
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
    paramSchema <-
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
    httpDataParser <-
        instanceD
            (pure [])
            [t|Servant.FromHttpApiData $(conT tyName)|]
            [ funD
                'Servant.parseQueryParam
                [ clause
                    []
                    ( normalB
                        ( lamCaseE $
                            ((cons `zip` enumStr) <&> \(con, str) -> match (litP $ stringL str) (normalB [|Right $(conE con)|]) [])
                                ++ [match wildP (normalB [|Left $(litE $ stringL ("Invald value for " ++ camelTo2 ' ' (nameBase tyName)))|]) []]
                        )
                    )
                    []
                ]
            ]
    return $ httpDataParser : paramSchema
