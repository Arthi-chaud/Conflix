{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Api.Endpoints.Artist (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Endpoints.Internal.Utils
import Conflix.Api.Models.Artist
import Conflix.Api.Models.Includeable (With)
import qualified Conflix.Api.Repos.Artist as Repo
import qualified Conflix.Api.Repos.ArtistMetadata as Repo
import Conflix.Common.OpenApi
import Conflix.Common.Server
import Data.UUID
import Servant

type API =
    OpenApiTag "Artist"
        :> "artists"
        :> ( ( Capture "id" UUID
                :> IncludeQueryParam ArtistInclude
                :> Summary "Get one artist"
                :> Get '[JSON] Artist
             )
                :<|> ( Capture "id" UUID
                        :> "metadata"
                        :> ReqBody '[JSON] ArtistMetadataDto
                        :> PostCreated '[JSON] NoContent
                     )
                :<|> ( FilterQueryParam ArtistFilter
                        :> IncludeQueryParam ArtistInclude
                        :> SortQueryParam ArtistSortingKey
                        :> PaginationQueryParam
                        :> Summary "Get many artists"
                        :> Get '[JSON] [Artist]
                     )
           )

endpoints :: ServerT API AppM
endpoints = getArtist :<|> postArtistMetadata :<|> getArtists

getArtist :: UUID -> Maybe (With ArtistInclude) -> AppM Artist
getArtist uuid include = do
    martist <- Repo.getArtistById uuid (toIncludes include)
    case martist of
        Just artist -> pure artist
        _ -> throwError $ mkError NotFound "Artist not found"

postArtistMetadata :: UUID -> ArtistMetadataDto -> AppM NoContent
postArtistMetadata artistId dto =
    Repo.addArtistMetadata dto artistId >>= \case
        Nothing -> throwError $ mkError NotFound "Artist not found"
        Just _ -> pure NoContent

getArtists :: ArtistFilter -> Maybe (With ArtistInclude) -> SortParam ArtistSortingKey -> PaginationParam -> AppM [Artist]
getArtists filters include sort page =
    Repo.getArtists
        filters
        (toSort sort ArtistName)
        (toPagination page)
        (toIncludes include)
