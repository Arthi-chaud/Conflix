module Conflix.Api.Repos.Movie (getMovieById, getMovies) where

import Conflix.Api.App
import Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Includeable as I
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Movie
import qualified Conflix.Api.Models.Movie as Model
import Conflix.Api.Models.Pagination
import Conflix.Api.Models.Sort
import Conflix.Api.Repos.Internal.Utils
import Data.Functor.Contravariant
import Data.UUID
import Rel8
import qualified TupleTH as Tuple

getMovieById :: (MonadDb m) => UUID -> With MovieInclude -> m (Maybe Model.Movie)
getMovieById mid include = do
    mmovie <- withDb $ runMaybe $ select $ do
        movie@(m, _, _, _, _) <- getMovies_ Nothing Nothing Nothing include
        where_ (m.uuid ==. lit mid)
        return movie
    return $ movieToModel <$> mmovie

getMovies :: (MonadDb m) => MovieFilter -> Sort MovieSortingKey -> Pagination -> With MovieInclude -> m [Model.Movie]
getMovies mfilter srt page include = do
    movies <- withDb $ run $ select $ getMovies_ (Just mfilter) (Just srt) (Just page) include
    return $ movieToModel <$> movies

getMovies_ ::
    Maybe MovieFilter ->
    Maybe (Sort MovieSortingKey) ->
    Maybe Pagination ->
    With MovieInclude ->
    Query
        ( Db.Movie Expr
        , MaybeTable Expr (MaybeTable Expr (Image Expr))
        , MaybeTable Expr (Package Expr)
        , MaybeTable Expr (Artist Expr)
        , MaybeTable Expr (File Expr)
        )
getMovies_ mfilter msort mpage include = do
    paginate mpage $ sortWith msort $(Tuple.proj 5 0) $ do
        movie <- each movieSchema
        ifFilter (.package) mfilter $ \packageId' -> do
            packageId <- (.uuid) <$> join_ packageSchema (.pk) movie.packagePk
            where_ (lit packageId' ==. packageId)
        ifFilter (.artist) mfilter $ \artistId' -> do
            artistId <- (.uuid) <$> join_ artistSchema (.pk) movie.artistPk
            where_ (lit artistId' ==. artistId)
        ifFilter (.movie_type) mfilter $ \type_ -> do
            where_ (lit (Enum type_) ==. Db.movieType movie)
        package <- joinInclude MoviePackage include packageSchema (.pk) movie.packagePk
        thumbnail <- joinIncludeM MovieThumbnail include imageSchema (.pk) movie.thumbnailPk
        artist <- ifWith MovieArtist include $ do
            artistPk <- (.artistPk) <$> join_ packageSchema (.pk) movie.packagePk
            join_ artistSchema (.pk) artistPk
        file <- joinInclude MovieFile include fileSchema (.pk) movie.filePk
        return (movie, thumbnail, package, artist, file)

movieToModel :: (Db.Movie Result, Maybe (Maybe (Image Result)), Maybe (Package Result), Maybe (Artist Result), Maybe (File Result)) -> Model.Movie
movieToModel (p, mthumbnail, mpackage, martist, mfile) =
    toModel
        ( p
        , fromMaybe $ toModelMaybe <$> mthumbnail
        , fromMaybe $ toModel <$> mpackage
        , fromMaybe $ toModel <$> martist
        , fromMaybe $ toModel <$> mfile
        )

instance SortKey MovieSortingKey where
    type Table MovieSortingKey = Db.Movie
    sort f = \case
        Sort MovieName o -> (.name) . f >$< toOrder o
        Sort MovieAddDate o -> (.registeredAt) . f >$< toOrder o
    defaultSort f = (.pk) . f >$< asc
