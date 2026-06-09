module Conflix.Api.Models.Internal.Utils (
    toSnakeCase,
    dropPrefix,
    deriveToJSONAndSchemaForRecord,
    deriveToJSONAndSchemaForEnum,
) where

import Data.Aeson
import Data.Aeson.TH
import qualified Data.Swagger.Schema as Schema
import Language.Haskell.TH

toSnakeCase :: String -> String
toSnakeCase = camelTo2 '_'

dropPrefix :: String -> String -> String
dropPrefix = drop . length

deriveToJSONAndSchemaForRecord :: Name -> String -> DecsQ
deriveToJSONAndSchemaForRecord tyName fieldPrefix = do
    toJson <- deriveToJSON defaultOptions{fieldLabelModifier = toSnakeCase . dropPrefix fieldPrefix} tyName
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
    return $ schemaInstance : toJson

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
