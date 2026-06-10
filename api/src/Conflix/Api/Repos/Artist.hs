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

getArtists :: (MonadDb m) => Sort ArtistSortingKey -> m [Model.Artist]
getArtists sort = do
    artists <- withDb $ run $ select $ getArtists_ (Just sort)
    return $ toModelF artists $ second (fmap toModel)

getArtists_ :: Maybe (Sort ArtistSortingKey) -> Query (Db.Artist Expr, MaybeTable Expr (Db.Image Expr))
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
        Just (Sort ArtistName order') -> artistName >$< toOrder order'
        Just (Sort AddDate order') -> artistRegisteredAt >$< toOrder order'
