module Conflix.Api.Repos.Chapter (
    getChapterById,
    getChapters,
    createChapter,
    ChapterCreationError (..),
) where

import Conflix.Api.App
import Conflix.Api.Db.Lock (MonadLockDb, withLockedDb)
import Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Chapter
import qualified Conflix.Api.Models.Chapter as Model
import Conflix.Api.Models.Includeable as I
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Pagination
import Conflix.Api.Models.Sort
import Conflix.Api.Repos.Internal.Utils
import Control.Monad
import Control.Monad.Except
import Data.Functor.Contravariant
import Data.Maybe (isJust)
import Data.UUID
import Rel8
import qualified TupleTH as Tuple

getChapterById :: (MonadDb m) => UUID -> With ChapterInclude -> m (Maybe Model.Chapter)
getChapterById cid include = do
    mchapter <- withDb $ runMaybe $ select $ do
        chapter@(c, _, _, _) <- getChapters_ Nothing Nothing Nothing include
        where_ (c.uuid ==. lit cid)
        return chapter
    return $ chapterToModel <$> mchapter

getChapters :: (MonadDb m) => ChapterFilter -> Sort ChapterSortingKey -> Pagination -> With ChapterInclude -> m [Model.Chapter]
getChapters cfilter srt page include = do
    chapters <- withDb $ run $ select $ getChapters_ (Just cfilter) (Just srt) (Just page) include
    return $ chapterToModel <$> chapters

getChapters_ ::
    Maybe ChapterFilter ->
    Maybe (Sort ChapterSortingKey) ->
    Maybe Pagination ->
    With ChapterInclude ->
    Query
        ( Db.Chapter Expr
        , MaybeTable Expr (MaybeTable Expr (Image Expr))
        , MaybeTable Expr (Movie Expr)
        , MaybeTable Expr (Artist Expr)
        )
getChapters_ cfilter msort mpage include = do
    paginate mpage $ sortWith msort $(Tuple.proj 4 0) $ do
        chapter <- each chapterSchema
        ifFilter (.movie) cfilter $ \movieId' -> do
            movieId <- (.uuid) <$> joinMovie chapter
            where_ (lit movieId' ==. movieId)
        ifFilter (.artist) cfilter $ \artistId' -> do
            artistPk <- (.artistPk) <$> joinMovie chapter
            artistId <- (.uuid) <$> join_ artistSchema (.pk) artistPk
            where_ (lit artistId' ==. artistId)
        thumbnail <- joinIncludeM ChapterThumbnail include imageSchema (.pk) chapter.thumbnailPk
        movie <- joinInclude ChapterMovie include movieSchema (.pk) chapter.moviePk
        artist <- ifWith ChapterArtist include $ do
            artistPk <- (.artistPk) <$> joinMovie chapter
            join_ artistSchema (.pk) artistPk
        return (chapter, thumbnail, movie, artist)
  where
    joinMovie chapter = join_ movieSchema (.pk) chapter.moviePk

chapterToModel :: (Db.Chapter Result, Maybe (Maybe (Image Result)), Maybe (Movie Result), Maybe (Artist Result)) -> Model.Chapter
chapterToModel (p, mthumbnail, mmovie, martist) =
    toModel
        ( p
        , fromMaybe $ toModelMaybe <$> mthumbnail
        , fromMaybe $ toModel <$> mmovie
        , fromMaybe $ toModel <$> martist
        )

instance SortKey ChapterSortingKey where
    type Table ChapterSortingKey = Db.Chapter
    defaultSort f = (.pk) . f >$< asc
    sort f = \case
        Sort ChapterName o -> (.name) . f >$< toOrder o
        Sort ChapterStartTime o -> (.startTime) . f >$< toOrder o

data ChapterCreationError = MovieNotFound | InvalidTimes | ChapterAlreadyExists

createChapter :: (MonadDb m, MonadLockDb m) => ChapterDTO -> m (Either ChapterCreationError Model.Chapter)
createChapter dto = withLockedDb $ runExceptT $ do
    when (dto.startTime > dto.endTime) $ throwError InvalidTimes
    when (dto.startTime < 0) $ throwError InvalidTimes
    mmoviePk <- withDb $ runMaybe $ do
        select $ limit 1 $ do
            m <- each movieSchema
            where_ (m.uuid ==. lit dto.movieId)
            return m.pk

    moviePk <-
        case mmoviePk of
            Nothing -> throwError MovieNotFound
            Just moviePk -> pure moviePk
    chapterExists <-
        isJust
            <$> withDb
                ( runMaybe $ do
                    select $ limit 1 $ do
                        c <- each chapterSchema
                        where_ (c.moviePk ==. lit moviePk)
                        where_ (c.startTime ==. lit dto.startTime)
                        where_ (c.endTime ==. lit dto.endTime)
                        return c.pk
                )
    when chapterExists $ throwError ChapterAlreadyExists

    chapter <-
        withDb $
            run1 $
                insert $
                    Insert
                        { rows =
                            values
                                [ Db.Chapter
                                    { pk = unsafeDefault
                                    , uuid = unsafeDefault
                                    , name = lit dto.name
                                    , startTime = lit dto.startTime
                                    , endTime = lit dto.endTime
                                    , thumbnailPk = Rel8.null
                                    , moviePk = lit moviePk
                                    }
                                ]
                        , onConflict = Abort
                        , into = chapterSchema
                        , returning = Returning id
                        }
    return $ chapterToModel (chapter, Nothing, Nothing, Nothing)
