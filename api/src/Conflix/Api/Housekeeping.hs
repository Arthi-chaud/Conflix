{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Housekeeping (runHousekeeping) where

import Conflix.Api.App (AppM, MonadDb (withDb), State (imageDir))
import Conflix.Api.Db.Lock (MonadLockDb (withLockedDb))
import Conflix.Api.Db.Models
import Conflix.Common.Image (deleteImageDir)
import Conflix.Common.Logger
import Control.Exception (finally)
import Control.Monad (forM_)
import Control.Monad.Reader
import Rel8

runHousekeeping :: AppM ()
runHousekeeping = withLockedDb $ do
    logInfo_ "Start of housekeeping"
    deleteEmptyPackages
    deleteUnusedArtists
    deleteOrphanImages
    logInfo_ "End of housekeeping"

deleteEmptyPackages :: AppM ()
deleteEmptyPackages = do
    deletedPks <- withDb $ run $ do
        delete $
            Delete
                { returning = Returning (.pk)
                , from = packageSchema
                , using = do
                    package <- each packageSchema
                    hasMovies <- exists $ do
                        movie <- each movieSchema
                        where_ (movie.packagePk ==. package.pk)
                    hasExtras <- exists $ do
                        extra <- each extraSchema
                        where_ (extra.packagePk ==. package.pk)
                    where_ $ and_ [not_ hasMovies, not_ hasExtras]
                    return package.pk
                , deleteWhere = \orphanPackagePk package ->
                    package.pk ==. orphanPackagePk
                }
    logInfo "Deleted packages" ["count" .= length deletedPks]

deleteUnusedArtists :: AppM ()
deleteUnusedArtists = do
    deletedPks <- withDb $ run $ do
        delete $
            Delete
                { returning = Returning (.pk)
                , from = artistSchema
                , using = do
                    artist <- each artistSchema
                    hasMovies <- exists $ do
                        movie <- each movieSchema
                        where_ (movie.artistPk ==. artist.pk)
                    hasExtras <- exists $ do
                        extra <- each extraSchema
                        where_ (extra.artistPk ==. artist.pk)
                    hasPackages <- exists $ do
                        package <- each packageSchema
                        where_ (package.artistPk ==. artist.pk)
                    where_ $
                        and_
                            [ not_ hasMovies
                            , not_ hasExtras
                            , not_ hasPackages
                            ]
                    return artist.pk
                , deleteWhere = \orphanArtistPk artist ->
                    artist.pk ==. orphanArtistPk
                }
    logInfo "Deleted artists" ["count" .= length deletedPks]

deleteOrphanImages :: AppM ()
deleteOrphanImages = do
    (uuids, ids) <- fmap unzip $ withDb $ run $ do
        delete $
            Delete
                { returning = Returning (\f -> (f.uuid, f.pk))
                , from = imageSchema
                , using = do
                    image <- each imageSchema
                    isAvatar <- exists $ do
                        artist <- each artistSchema
                        where_ (artist.imagePk ==. nullify image.pk)
                    isPosterOrBanner <- exists $ do
                        package <- each packageSchema
                        where_ $
                            or_
                                [ package.bannerPk ==. nullify image.pk
                                , package.posterPk ==. nullify image.pk
                                , package.logoPk ==. nullify image.pk
                                , package.backdropPk ==. nullify image.pk
                                ]
                    isMovieThumbnail <- exists $ do
                        movie <- each movieSchema
                        where_ (movie.thumbnailPk ==. nullify image.pk)
                    isExtraThumbnail <- exists $ do
                        extra <- each extraSchema
                        where_ (extra.thumbnailPk ==. nullify image.pk)
                    isChapterThumbnail <- exists $ do
                        chapter <- each chapterSchema
                        where_ (chapter.thumbnailPk ==. nullify image.pk)
                    where_ $
                        and_ $
                            not_
                                <$> [ isAvatar
                                    , isPosterOrBanner
                                    , isMovieThumbnail
                                    , isExtraThumbnail
                                    , isChapterThumbnail
                                    ]
                    return image.pk
                , deleteWhere = \orphanImagePk image ->
                    image.pk ==. orphanImagePk
                }

    withDb $
        run_ $
            delete $
                Delete
                    { returning = NoReturning
                    , from = fileSchema
                    , using = pure ()
                    , deleteWhere = \_ file ->
                        foldr
                            (\id' rest -> file.pk ==. litExpr id' ||. rest)
                            false
                            ids
                    }

    imageRootDir <- asks (.imageDir)
    liftIO $ forM_ uuids $ \uuid -> do
        deleteImageDir imageRootDir uuid `finally` pure ()
    logInfo "Deleted images" ["count" .= length uuids]
