{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Endpoints.Index (API, endpoints) where

import Conflix.Api.App
import Conflix.Common.BuildInfo
import Control.Monad.IO.Class
import Data.Aeson
import Data.Swagger
import GHC.Generics
import Lens.Micro
import Servant
import Servant.Swagger.Tag

type API = SwaggerTag "Index" :> Summary "Index endpoint. Provides build number" :> Get '[JSON] IndexResponse

data IndexResponse = IndexResponse
    { message :: String
    , version :: String
    }
    deriving (Eq, Show, Generic)

instance ToJSON IndexResponse
instance ToSchema IndexResponse where
    declareNamedSchema proxy =
        genericDeclareNamedSchema defaultSchemaOptions proxy
            & mapped
                . schema
                . example
                ?~ toJSON (IndexResponse "Generic welcome message" "v0.0.1")

endpoints :: ServerT API AppM
endpoints = IndexResponse "Welcome to Conflix's API" <$> liftIO buildTagOrCommit
