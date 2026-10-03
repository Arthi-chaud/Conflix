{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Repos.PackageMetadata (addPackageMetadata) where

import Conflix.Api.App
import Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Internal.FromDbToModel
import qualified Conflix.Api.Models.Package as Model
import Data.UUID
import Rel8

addPackageMetadata ::
    (MonadDb m) =>
    Model.PackageMetadataDto ->
    UUID ->
    m (Maybe Model.PackageMetadata)
addPackageMetadata metadata packageId = do
    mmetadata <- withDb $ runMaybe $ do
        insert $
            Insert
                { rows = do
                    package <- each packageSchema
                    where_ (package.uuid ==. lit packageId)
                    return $
                        Db.PackageMetadata
                            { tmdbId = lit metadata.tmdbId
                            , packagePk = package.pk
                            , rating = lit metadata.rating
                            , description = lit metadata.description
                            , tagline = lit metadata.tagline
                            , pk = nextval "package_metadata_pk_seq"
                            }
                , onConflict =
                    DoUpdate $
                        Upsert
                            { updateWhere = \_ _ -> lit True
                            , -- NOTE: there will only be one row to update, so we select them all
                              conflict = OnConstraint "package_metadata_fk_unique"
                            , set = \_ row ->
                                row
                                    { tmdbId = lit metadata.tmdbId
                                    , rating = lit metadata.rating
                                    , description = lit metadata.description
                                    , tagline = lit metadata.tagline
                                    }
                            }
                , into = packageMetadataSchema
                , returning = Returning id
                }
    return $ toModel <$> mmetadata
