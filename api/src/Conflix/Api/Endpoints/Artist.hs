{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Endpoints.Artist (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Error
import Conflix.Api.Models.Artist
import Conflix.Api.Repos.Artist (getArtistById)
import Control.Monad.Error.Class (MonadError)
import Data.UUID
import Servant
import Servant.Swagger.Tag

type API =
    SwaggerTag "Artist"
        :> "artists"
        :> (Capture "id" UUID :> Summary "Get one artist" :> Get '[JSON] Artist)

endpoints :: (MonadDb m, MonadError ServerError m) => ServerT API m
endpoints = \uuid -> do
    martist <- getArtistById uuid
    case martist of
        Just artist -> pure artist
        _ -> throwError $ mkError NotFound "Artist not found"
