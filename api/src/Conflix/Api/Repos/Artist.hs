module Conflix.Api.Repos.Artist (getArtistById, getArtists) where

import Conflix.Api.App
import Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Artist (ArtistSortingKey (..))
import qualified Conflix.Api.Models.Artist as Model
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Sort
import Data.Bifunctor
import Data.Functor.Contravariant
import Data.UUID
import Rel8

getArtistById :: (MonadDb m) => UUID -> m (Maybe Model.Artist)
getArtistById aid = do
    martist <- withDb $ runMaybe $ select $ do
        (artist, mimage) <- getArtists_ Nothing
        where_ (artistId artist ==. lit aid)
        return (artist, mimage)
    return $ toModelF martist $ second (fmap toModel)

getArtists :: (MonadDb m) => ArtistSortingKey -> SortOrder -> m [Model.Artist]
getArtists sortBy order = do
    artists <- withDb $ run $ select $ getArtists_ (Just (sortBy, order))
    return $ toModelF artists $ second (fmap toModel)

getArtists_ :: Maybe (ArtistSortingKey, SortOrder) -> Query (Db.Artist Expr, MaybeTable Expr (Db.Image Expr))
getArtists_ msort = do
    artist <- orderBy sort $ each artistSchema
    mimage <- optional $ do
        image <- each imageSchema
        where_ $ nullify (imagePk image) ==? artistImagePk artist
        return image
    return (artist, mimage)
  where
    sort = case msort of
        Nothing -> mempty
        Just (ArtistName, order') -> artistName >$< toOrder order'
        Just (AddDate, order') -> artistRegisteredAt >$< toOrder order'
