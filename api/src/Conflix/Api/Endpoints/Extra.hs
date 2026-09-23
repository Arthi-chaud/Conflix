{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Api.Endpoints.Extra (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Endpoints.Internal.Utils
import Conflix.Api.Models.Extra
import Conflix.Api.Models.Includeable (With)
import qualified Conflix.Api.Repos.Extra as Repo
import Conflix.Common.OpenApi
import Conflix.Common.Server
import Data.UUID
import Servant

type API =
    OpenApiTag "Extra"
        :> "extras"
        :> ( ( Capture "id" UUID
                :> IncludeQueryParam ExtraInclude
                :> Summary "Get one extra"
                :> Get '[JSON] Extra
             )
                :<|> ( FilterQueryParam ExtraFilter
                        :> IncludeQueryParam ExtraInclude
                        :> SortQueryParam ExtraSortingKey
                        :> PaginationQueryParam
                        :> Summary "Get many extras"
                        :> Get '[JSON] [Extra]
                     )
           )

endpoints :: ServerT API AppM
endpoints = getExtra :<|> getExtras

getExtra :: UUID -> Maybe (With ExtraInclude) -> AppM Extra
getExtra uuid include = do
    mextra <- Repo.getExtraById uuid (toIncludes include)
    case mextra of
        Just extra -> pure extra
        _ -> throwError $ mkError NotFound "Extra not found"

getExtras :: ExtraFilter -> Maybe (With ExtraInclude) -> SortParam ExtraSortingKey -> PaginationParam -> AppM [Extra]
getExtras pfilter include sort page = Repo.getExtras pfilter (toSort sort ExtraName) (toPagination page) (toIncludes include)
