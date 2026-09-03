module Conflix.Api.Models.Internal.Utils (
    toSnakeCase,
    dropPrefix,

    -- * Enums
    deriveEnumSerialiser,
    deriveEnumParser,

    -- * Records
    deriveRecordSerialiser,
    deriveRecordParser,
) where

import Conflix.Api.Models.Includeable
import qualified Conflix.Api.Models.Internal.Enum as Enum
import Control.Monad
import Data.Aeson
import Data.Aeson.Key
import Data.Aeson.TH as Aeson
import Data.Function
import Data.Functor
import Data.List (isPrefixOf)
import qualified Data.Swagger as Swagger
import qualified Data.Swagger.Schema as Schema
import qualified Data.Text as T
import Language.Haskell.TH
import Language.Haskell.TH.Datatype
import Lens.Micro
import Servant (FromHttpApiData)
import qualified Servant

toSnakeCase :: String -> String
toSnakeCase = camelTo2 '_'

uuidToId :: String -> String
uuidToId "uuid" = "id"
uuidToId s = s

dropPrefix :: String -> String -> String
dropPrefix pfix s = if pfix `isPrefixOf` s then drop (length pfix) s else s

-- | Derive an instance of 'ToJSON' and 'ToSchema' for record.
--
-- The string argument is the field prefix to remove when serialising
deriveRecordSerialiser :: Name -> String -> DecsQ
deriveRecordSerialiser tyName fieldPrefix = do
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

-- | Derive an instance of 'FromJSON' and 'ToSchema' for record.
--
-- The string argument is the field prefix in the ADT
deriveRecordParser :: Name -> String -> DecsQ
deriveRecordParser tyName fieldPrefix = do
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

-- | Derives an instance for 'ToJSON' and 'ToSchema', using the 'StrEnum', 'Bounded' and 'Enum' instances of the enum data type
deriveEnumSerialiser :: Name -> DecsQ
deriveEnumSerialiser tyName = do
    toJson <- [d|instance ToJSON $(conT tyName) where toJSON = String . Enum.toString|]
    toSchema <-
        instanceD
            (pure [])
            [t|Schema.ToSchema $(conT tyName)|]
            [ funD
                'Schema.declareNamedSchema
                [ clause
                    [wildP]
                    ( normalB
                        [|
                            pure $
                                Swagger.NamedSchema (Just $(litE $ StringL $ nameBase tyName)) $
                                    mempty
                                        & Swagger.type_ ?~ Swagger.SwaggerString
                                        & Swagger.enum_ ?~ map Enum.toString ([minBound .. maxBound] :: [$(conT tyName)])
                            |]
                    )
                    []
                ]
            ]
    return $ toSchema : toJson

-- | Derive an instance of 'ParamSchema', 'FromHttpApiData' and 'FromJSON' for enum
deriveEnumParser :: Name -> DecsQ
deriveEnumParser tyName = do
    paramSchema <-
        [d|
            instance Swagger.ToParamSchema $(conT tyName) where
                toParamSchema _ =
                    mempty
                        & Swagger.type_ ?~ Swagger.SwaggerString
                        & Swagger.enum_ ?~ map Enum.toString ([minBound .. maxBound] :: [$(conT tyName)])
            |]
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
                            [ let varName = mkName "a" in match (conP 'String [varP varName]) (normalB $ parser varName [|fail . T.unpack|]) []
                            , match wildP (normalB [|fail $ "Expected a string when parsing " ++ $(litE $ stringL $ nameBase tyName) ++ " enum"|]) []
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
                [ let argName = mkName "strEnum"
                   in clause
                        [varP argName]
                        (normalB $ parser argName [|Left|])
                        []
                ]
            ]
    return $ httpDataParser : fromJson : paramSchema
  where
    parser argName errWrapper =
        [|
            let
                enumVals = ([minBound .. maxBound] :: [$(conT tyName)])
                enumMap = map Enum.toString enumVals `zip` enumVals
             in
                maybe
                    ($errWrapper ("Invalid value for " <> $(litE $ stringL $ nameBase tyName) <> ":" <> $(varE argName)))
                    pure
                    (lookup $(varE argName) enumMap)
            |]
