{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Repos.ArtistMetadata (addArtistMetadata) where

import Conflix.Api.App
import Conflix.Api.Db.Models as Db
import qualified Conflix.Api.Models.Artist as Model
import Conflix.Api.Models.Internal.FromDbToModel
import Data.UUID
import Rel8

addArtistMetadata ::
    (MonadDb m) =>
    Model.ArtistMetadataDto ->
    UUID ->
    m (Maybe Model.ArtistMetadata)
addArtistMetadata metadata artistId = do
    mmetadata <- withDb $ runMaybe $ do
        insert $
            Insert
                { rows = do
                    artist <- each artistSchema
                    where_ (artist.uuid ==. lit artistId)
                    return $
                        Db.ArtistMetadata
                            { discogsId = lit metadata.discogsId
                            , description = lit metadata.description
                            , artistPk = artist.pk
                            , pk = nextval "artist_metadata_pk_seq"
                            }
                , onConflict =
                    DoUpdate $
                        Upsert
                            { updateWhere = \_ _ -> lit True
                            , -- NOTE: there will only be one row to update, so we select them all
                              conflict = OnConstraint "artist_metadata_fk_unique"
                            , set = \_ row ->
                                row
                                    { discogsId = lit metadata.discogsId
                                    , description = lit metadata.description
                                    }
                            }
                , into = artistMetadataSchema
                , returning = Returning id
                }
    return $ toModel <$> mmetadata
