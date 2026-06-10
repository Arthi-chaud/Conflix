{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Api.Endpoints.Artist (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Error
import Conflix.Api.Models.Artist
import Conflix.Api.Models.Sort
import qualified Conflix.Api.Repos.Artist as Repo
import Data.Maybe (fromMaybe)
import Data.UUID
import Servant
import Servant.Swagger.Tag

type API =
    SwaggerTag "Artist"
        :> "artists"
        :> ( (Capture "id" UUID :> Summary "Get one artist" :> Get '[JSON] Artist)
                :<|> (QueryParam "sort" ArtistSortingKey :> QueryParam "order" SortOrder :> Summary "Get many artists" :> Get '[JSON] [Artist])
           )

endpoints :: ServerT API AppM
endpoints = getArtist :<|> getArtists

getArtist :: UUID -> AppM Artist
getArtist uuid = do
    martist <- Repo.getArtistById uuid
    case martist of
        Just artist -> pure artist
        _ -> throwError $ mkError NotFound "Artist not found"

getArtists :: Maybe ArtistSortingKey -> Maybe SortOrder -> AppM [Artist]
getArtists msort morder = Repo.getArtists (fromMaybe ArtistName msort) (fromMaybe Asc morder)
