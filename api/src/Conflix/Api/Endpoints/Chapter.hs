{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Endpoints.Chapter (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Endpoints.Internal.Utils
import Conflix.Api.Models.Chapter
import Conflix.Api.Models.Includeable (With)
import qualified Conflix.Api.Repos.Chapter as Repo
import Conflix.Common.Server
import Conflix.Common.Swagger
import Control.Monad
import Data.UUID
import Servant

type API =
    SwaggerTag "Chapter"
        :> "chapters"
        :> ( ( Capture "id" UUID
                :> IncludeQueryParam ChapterInclude
                :> Summary "Get one chapter"
                :> Get '[JSON] Chapter
             )
                :<|> ( Summary "Register a new chapter"
                        :> ReqBody '[JSON] ChapterDTO
                        :> PostCreated '[JSON] Chapter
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
endpoints = getChapter :<|> createChapter :<|> getChapters

createChapter :: ChapterDTO -> AppM Chapter
createChapter =
    Repo.createChapter >=> \case
        Left Repo.MovieNotFound -> throwError $ mkError NotFound "Unknown movie id"
        Left Repo.InvalidTimes -> throwError $ mkError BadRequest "Start time must be positive and inferior to end time"
        Left Repo.ChapterAlreadyExists -> throwError $ mkError Conflict "A chapter at these times already exists for that movie"
        Right chapter -> return chapter

getChapter :: UUID -> Maybe (With ChapterInclude) -> AppM Chapter
getChapter uuid include = do
    mchapter <- Repo.getChapterById uuid (toIncludes include)
    case mchapter of
        Just chapter -> pure chapter
        _ -> throwError $ mkError NotFound "Chapter not found"

getChapters :: ChapterFilter -> Maybe (With ChapterInclude) -> SortParam ChapterSortingKey -> PaginationParam -> AppM [Chapter]
getChapters cfilter include sort page = Repo.getChapters cfilter (toSort sort ChapterName) (toPagination page) (toIncludes include)
