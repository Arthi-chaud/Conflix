{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Endpoints.Artist (API, endpoints) where

import Conflix.Api.App
import Data.Aeson
import Data.Swagger
import Data.UUID
import GHC.Generics
import Servant
import Servant.Swagger.Tag

type API =
    SwaggerTag "Artist"
        :> "artists"
        :> (Capture "id" UUID :> Summary "Get one artist" :> Get '[JSON] ArtistResponse)

data ArtistResponse = ArtistResponse
    { id :: UUID
    , name :: String
    }
    deriving (Eq, Show, Generic)

instance ToJSON ArtistResponse

instance ToSchema ArtistResponse

endpoints :: (MonadDb m) => ServerT API m
endpoints = \uuid -> return $ ArtistResponse uuid "ABBA"
