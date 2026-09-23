{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Api.Endpoints.Movie (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Endpoints.Internal.Utils
import Conflix.Api.Models.Includeable (With)
import Conflix.Api.Models.Movie
import qualified Conflix.Api.Repos.Movie as Repo
import Conflix.Common.OpenApi
import Conflix.Common.Server
import Data.UUID
import Servant

type API =
    OpenApiTag "Movie"
        :> "movies"
        :> ( ( Capture "id" UUID
                :> IncludeQueryParam MovieInclude
                :> Summary "Get one movie"
                :> Get '[JSON] Movie
             )
                :<|> ( FilterQueryParam MovieFilter
                        :> IncludeQueryParam MovieInclude
                        :> SortQueryParam MovieSortingKey
                        :> PaginationQueryParam
                        :> Summary "Get many movies"
                        :> Get '[JSON] [Movie]
                     )
           )

endpoints :: ServerT API AppM
endpoints = getMovie :<|> getMovies

getMovie :: UUID -> Maybe (With MovieInclude) -> AppM Movie
getMovie uuid include = do
    mmovie <- Repo.getMovieById uuid (toIncludes include)
    case mmovie of
        Just movie -> pure movie
        _ -> throwError $ mkError NotFound "Movie not found"

getMovies :: MovieFilter -> Maybe (With MovieInclude) -> SortParam MovieSortingKey -> PaginationParam -> AppM [Movie]
getMovies pfilter include sort page = Repo.getMovies pfilter (toSort sort MovieName) (toPagination page) (toIncludes include)
