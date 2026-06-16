module Conflix.Api.Repos.Artist (getArtistById, getArtists) where

import Conflix.Api.App
import Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Artist (ArtistSortingKey (..))
import qualified Conflix.Api.Models.Artist as Model
import Conflix.Api.Models.Includeable as I
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Pagination
import Conflix.Api.Models.Sort
import Conflix.Api.Repos.Internal.Utils
import Data.Bifunctor
import Data.Functor.Contravariant
import Data.UUID
import Rel8

getArtistById :: (MonadDb m) => UUID -> With Model.ArtistInclude -> m (Maybe Model.Artist)
getArtistById aid include = do
    martist <- withDb $ runMaybe $ select $ do
        artist@(a, _) <- getArtists_ Nothing Nothing include
        where_ (artistId a ==. lit aid)
        return artist
    return $ toModelF martist $ second (fmap toModelMaybe . I.fromMaybe)

getArtists :: (MonadDb m) => Sort ArtistSortingKey -> Pagination -> With Model.ArtistInclude -> m [Model.Artist]
getArtists sort page include = do
    artists <- withDb $ run $ select $ getArtists_ (Just sort) (Just page) include
    return $ toModelF artists $ second (fmap toModelMaybe . I.fromMaybe)

getArtists_ ::
    Maybe (Sort ArtistSortingKey) ->
    Maybe Pagination ->
    With Model.ArtistInclude ->
    Query (Db.Artist Expr, MaybeTable Expr (MaybeTable Expr (Db.Image Expr)))
getArtists_ msort mpage include = do
    artist <- paginate $ orderBy sort $ each artistSchema
    mimage <- includeIf Model.ArtistImage include $ optional $ do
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
