{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Api.Endpoints.Package (API, endpoints) where

import Conflix.Api.App
import Conflix.Api.Endpoints.Internal.Utils
import Conflix.Api.Models.Includeable (With)
import Conflix.Api.Models.Package
import qualified Conflix.Api.Repos.Package as Repo
import qualified Conflix.Api.Repos.PackageMetadata as Repo
import Conflix.Common.OpenApi
import Conflix.Common.Server
import Data.UUID
import Servant

type API =
    OpenApiTag "Package"
        :> "packages"
        :> ( ( Capture "id" UUID
                :> IncludeQueryParam PackageInclude
                :> Summary "Get one package"
                :> Get '[JSON] Package
             )
                :<|> ( Capture "id" UUID
                        :> ReqBody '[JSON] UpdatePackage
                        :> Summary "Update info about a file"
                        :> Put '[JSON] Package
                     )
                :<|> ( Capture "id" UUID
                        :> "metadata"
                        :> ReqBody '[JSON] PackageMetadataDto
                        :> Summary "Add metadata from external providers"
                        :> PostCreated '[JSON] NoContent
                     )
                :<|> ( FilterQueryParam PackageFilter
                        :> IncludeQueryParam PackageInclude
                        :> SortQueryParam PackageSortingKey
                        :> PaginationQueryParam
                        :> Summary "Get many packages"
                        :> Get '[JSON] [Package]
                     )
           )

endpoints :: ServerT API AppM
endpoints = getPackage :<|> updatePackage :<|> postPackageMetadata :<|> getPackages

updatePackage :: UUID -> UpdatePackage -> AppM Package
updatePackage packageId dto =
    Repo.updateFile packageId dto >>= \case
        Just file -> pure file
        _ -> throwError $ mkError NotFound "File not found"

getPackage :: UUID -> Maybe (With PackageInclude) -> AppM Package
getPackage uuid include = do
    mpackage <- Repo.getPackageById uuid (toIncludes include)
    case mpackage of
        Just package -> pure package
        _ -> throwError $ mkError NotFound "Package not found"

getPackages :: PackageFilter -> Maybe (With PackageInclude) -> SortParam PackageSortingKey -> PaginationParam -> AppM [Package]
getPackages pfilter include sort page = Repo.getPackages pfilter (toSort sort PackageName) (toPagination page) (toIncludes include)

postPackageMetadata :: UUID -> PackageMetadataDto -> AppM NoContent
postPackageMetadata artistId dto =
    Repo.addPackageMetadata dto artistId >>= \case
        Nothing -> throwError $ mkError NotFound "Package not found"
        Just _ -> pure NoContent
