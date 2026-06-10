{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Endpoints.Artist (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Models.Artist
import Conflix.Api.Models.Image
import Control.Monad.IO.Class
import Data.Time
import Data.UUID
import Servant
import Servant.Swagger.Tag

type API =
    SwaggerTag "Artist"
        :> "artists"
        :> (Capture "id" UUID :> Summary "Get one artist" :> Get '[JSON] Artist)

endpoints :: (MonadDb m, MonadIO m) => ServerT API m
endpoints = \uuid -> do
    r <- liftIO $ getCurrentTime
    return $
        Artist
            uuid
            "ABBA"
            r
            ( Just $
                Image
                    uuid
                    Avatar
                    (Just $ unsafeToBlurhash "AAAA")
                    (Just 1)
                    (Just [])
            )
