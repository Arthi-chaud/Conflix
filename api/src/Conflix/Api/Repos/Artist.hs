module Conflix.Api.Repos.Artist (getArtistById, getArtists) where

import Conflix.Api.App
import Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Artist (ArtistSortingKey (..))
import qualified Conflix.Api.Models.Artist as Model
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Pagination
import Conflix.Api.Models.Sort
import Data.Bifunctor
import Data.Functor.Contravariant
import Data.UUID
import Rel8

getArtistById :: (MonadDb m) => UUID -> m (Maybe Model.Artist)
getArtistById aid = do
    martist <- withDb $ runMaybe $ select $ do
        (artist, mimage) <- getArtists_ Nothing Nothing
        where_ (artistId artist ==. lit aid)
        return (artist, mimage)
    return $ toModelF martist $ second (fmap toModel)

getArtists :: (MonadDb m) => Sort ArtistSortingKey -> Pagination -> m [Model.Artist]
getArtists sort page = do
    artists <- withDb $ run $ select $ getArtists_ (Just sort) (Just page)
    return $ toModelF artists $ second (fmap toModel)

getArtists_ ::
    Maybe (Sort ArtistSortingKey) ->
    Maybe Pagination ->
    Query (Db.Artist Expr, MaybeTable Expr (Db.Image Expr))
getArtists_ msort mpage = do
    artist <- paginate $ orderBy sort $ each artistSchema
    mimage <- optional $ do
        image <- each imageSchema
        where_ $ nullify (imagePk image) ==? artistImagePk artist
        return image
    return (artist, mimage)
  where
    paginate = case mpage of
        Nothing -> id
        Just (Pagination{..}) -> limit pageSize . offset skip
    sort =
        mconcat $
            ( case msort of
                Nothing -> mempty
                Just (Sort ArtistName order') -> artistName >$< toOrder order'
                Just (Sort AddDate order') -> artistRegisteredAt >$< toOrder order'
            )
                : [artistPk >$< asc]
