module Conflix.Api.Repos.Artist (getArtistById, getArtists) where

import Conflix.Api.App
import Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Artist (ArtistFilter (..), ArtistSortingKey (..))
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
        artist@(a, _) <- getArtists_ Nothing Nothing Nothing include
        where_ (a.uuid ==. lit aid)
        return artist
    return $ toModelF martist $ second (fmap toModelMaybe . I.fromMaybe)

getArtists :: (MonadDb m) => ArtistFilter -> Sort ArtistSortingKey -> Pagination -> With Model.ArtistInclude -> m [Model.Artist]
getArtists filters srt page include = do
    artists <- withDb $ run $ select $ getArtists_ (Just filters) (Just srt) (Just page) include
    return $ toModelF artists $ second (fmap toModelMaybe . I.fromMaybe)

getArtists_ ::
    Maybe ArtistFilter ->
    Maybe (Sort ArtistSortingKey) ->
    Maybe Pagination ->
    With Model.ArtistInclude ->
    Query (Db.Artist Expr, MaybeTable Expr (MaybeTable Expr (Db.Image Expr)))
getArtists_ afilter msort mpage include = do
    artist <- paginate mpage $ sortWith msort $ do
        artist <- each artistSchema
        ifFilter (.name) afilter $ \artistName -> do
            where_ (artist.name ==. lit artistName)
        return artist
    mimage <- joinIncludeM Model.ArtistImage include imageSchema (.pk) artist.imagePk
    return (artist, mimage)

instance SortKey ArtistSortingKey where
    type Table ArtistSortingKey = Db.Artist
    sort = \case
        Sort ArtistName o -> (.name) >$< toOrder o
        Sort ArtistAddDate o -> (.registeredAt) >$< toOrder o
    defaultSort = (.pk) >$< asc
