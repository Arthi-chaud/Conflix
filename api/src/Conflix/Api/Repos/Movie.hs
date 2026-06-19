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

getMovieById :: (MonadDb m) => UUID -> With MovieInclude -> m (Maybe Model.Movie)
getMovieById mid include = do
    mmovie <- withDb $ runMaybe $ select $ do
        movie@(m, _, _, _, _) <- getMovies_ Nothing Nothing Nothing include
        where_ (Db.movieId m ==. lit mid)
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
getMovies_ pfilter msort mpage include = do
    movie <- paginate mpage $ sortWith msort $ do
        movie <- each movieSchema
        ifFilter Model.package pfilter $ \packageId' -> do
            packageId <- Db.packageId <$> join_ packageSchema Db.packagePk (Db.moviePackagePk movie)
            where_ (lit packageId' ==. packageId)
        ifFilter Model.artist pfilter $ \artistId' -> do
            artistId <- Db.artistId <$> join_ artistSchema Db.artistPk (Db.movieArtistPk movie)
            where_ (lit artistId' ==. artistId)
        ifFilter Model.movie_type pfilter $ \type_ -> do
            where_ (lit (Enum type_) ==. Db.movieType movie)
        return movie
    package <- joinInclude MoviePackage include packageSchema Db.packagePk (Db.moviePackagePk movie)
    thumbnail <- joinIncludeM MovieThumbnail include imageSchema Db.imagePk (Db.movieThumbnailPk movie)
    artist <- ifWith MovieArtist include $ do
        artistPk <- Db.packageArtistPk <$> join_ packageSchema Db.packagePk (Db.moviePackagePk movie)
        join_ artistSchema Db.artistPk artistPk
    file <- joinInclude MovieFile include fileSchema Db.filePk (Db.movieFilePk movie)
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
    sort = \case
        Sort MovieName o -> Db.movieName >$< toOrder o
        Sort MovieAddDate o -> Db.movieRegisteredAt >$< toOrder o
    defaultSort = Db.moviePk >$< asc
