{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Endpoints.Chapter (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Endpoints.Internal.Utils
import Conflix.Api.Error
import Conflix.Api.Models.Chapter
import Conflix.Api.Models.Includeable (With)
import qualified Conflix.Api.Repos.Chapter as Repo
import Data.UUID
import Servant
import Servant.Swagger.Tag

type API =
    SwaggerTag "Chapter"
        :> "chapters"
        :> ( ( Capture "id" UUID
                :> IncludeQueryParam ChapterInclude
                :> Summary "Get one chapter"
                :> Get '[JSON] Chapter
             )
                :<|> ( FilterQueryParam ChapterFilter
                        :> IncludeQueryParam ChapterInclude
                        :> SortQueryParam ChapterSortingKey
                        :> PaginationQueryParam
                        :> Summary "Get many chapters"
                        :> Get '[JSON] [Chapter]
                     )
           )

endpoints :: ServerT API AppM
endpoints = getChapter :<|> getChapters

getChapter :: UUID -> Maybe (With ChapterInclude) -> AppM Chapter
getChapter uuid include = do
    mchapter <- Repo.getChapterById uuid (toIncludes include)
    case mchapter of
        Just chapter -> pure chapter
        _ -> throwError $ mkError NotFound "Chapter not found"

getChapters :: ChapterFilter -> Maybe (With ChapterInclude) -> SortParam ChapterSortingKey -> PaginationParam -> AppM [Chapter]
getChapters cfilter include sort page = Repo.getChapters cfilter (toSort sort ChapterName) (toPagination page) (toIncludes include)
