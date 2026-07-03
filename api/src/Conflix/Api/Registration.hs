module Conflix.Api.Registration (register) where

import Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Registration as Reg
import Conflix.Api.Repos.MonadDb
import Control.Monad
import Control.Monad.Except
import Data.Maybe
import Data.Text
import Data.UUID
import Rel8

register :: (MonadLockDb m, MonadDb m) => RegistrationDTO -> m (Either RegistrationError RegistrationResponse)
register dto = withLockedDb $ runExceptT $ do
    guardUniqueMovieName dto
    guardUniqueExtraName dto
    file <- do
        mfile <-
            withDb $
                runMaybe $
                    insert $
                        Insert fileSchema (values [toRowValue dto.file]) DoNothing (Returning id)
        maybe (throwError FileAlreadyExists) pure mfile
    p@(packageArtist, packageArtistIsNew) <- resolveArtist dto.package.artistName
    (videoArtist, videoArtistIsNew) <-
        let artistName = either (.artistName) (.artistName) $ toEither dto.video
         in if artistName == dto.package.artistName then pure p else resolveArtist artistName
    (package, packageIsNew) <- resolvePackage dto.package packageArtist
    videoId <- case dto.video of
        Reg.Movie mdto -> createMovie mdto package videoArtist file
        Reg.Extra vdto -> createExtra vdto package videoArtist file
    return $
        RegistrationResponse
            { package = RegisteredItem package.uuid packageIsNew
            , packageArtist = RegisteredItem packageArtist.uuid packageArtistIsNew
            , videoId = videoId
            , videoArtist = RegisteredItem videoArtist.uuid videoArtistIsNew
            , fileId = file.uuid
            }

createMovie :: (MonadDb m) => MovieDTO -> Package Result -> Artist Result -> File Result -> m UUID
createMovie dto package artist file =
    withDb $
        run1 $
            insert $
                Insert
                    { rows =
                        values
                            [ Db.Movie
                                { packagePk = lit package.pk
                                , movieType = lit $ Enum dto.movieType
                                , filePk = lit file.pk
                                , artistPk = lit artist.pk
                                , registeredAt = unsafeDefault
                                , uuid = unsafeDefault
                                , thumbnailPk = Rel8.null
                                , pk = unsafeDefault
                                , name = lit dto.name
                                }
                            ]
                    , onConflict = Abort
                    , into = movieSchema
                    , returning = Returning (.uuid)
                    }

createExtra :: (MonadDb m) => ExtraDTO -> Package Result -> Artist Result -> File Result -> m UUID
createExtra dto package artist file =
    withDb $
        run1 $
            insert $
                Insert
                    { rows =
                        values
                            [ Db.Extra
                                { packagePk = lit package.pk
                                , extraType = lit $ Enum dto.extraType
                                , index = maybe Rel8.null (Rel8.nullify . lit) dto.index
                                , filePk = lit file.pk
                                , artistPk = lit artist.pk
                                , registeredAt = unsafeDefault
                                , uuid = unsafeDefault
                                , thumbnailPk = Rel8.null
                                , pk = unsafeDefault
                                , name = lit dto.name
                                }
                            ]
                    , onConflict = Abort
                    , into = extraSchema
                    , returning = Returning (.uuid)
                    }

resolveArtist :: (MonadDb m) => Text -> m (Artist Result, Bool)
resolveArtist aName = withDb $ run1 $ do
    newArtist <-
        insert $
            Insert
                { rows = values [Artist{registeredAt = unsafeDefault, imagePk = Rel8.null, uuid = unsafeDefault, pk = unsafeDefault, name = lit aName}]
                , onConflict = DoNothing
                , into = artistSchema
                , returning = Returning (,lit True)
                }
    existingArtist <- select $ do
        a <- each artistSchema
        where_ (a.name ==. lit aName)
        return (a, lit False)
    pure $ limit 1 $ union newArtist existingArtist

resolvePackage :: (MonadDb m) => PackageDTO -> Artist Result -> m (Package Result, Bool)
resolvePackage dto artist = withDb $ run1 $ do
    newPackage <-
        insert $
            Insert
                { rows =
                    values
                        [ Package
                            { releaseDate = lit dto.releaseDate
                            , posterPk = Rel8.null
                            , bannerPk = Rel8.null
                            , artistPk = lit artist.pk
                            , registeredAt = unsafeDefault
                            , uuid = unsafeDefault
                            , pk = unsafeDefault
                            , name = lit dto.name
                            }
                        ]
                , onConflict = DoNothing
                , into = packageSchema
                , returning = Returning (,lit True)
                }

    existingPackage <- select $ do
        p <- each packageSchema
        where_ (p.name ==. lit dto.name)
        a <- each artistSchema
        where_ (a.pk ==. p.artistPk)
        where_ (a.uuid ==. lit artist.uuid)
        return (p, lit False)
    pure $ limit 1 $ union newPackage existingPackage

guardUniqueMovieName :: (MonadDb m) => RegistrationDTO -> ExceptT RegistrationError m ()
guardUniqueMovieName (RegistrationDTO _ _ (Reg.Movie (MovieDTO mName _ aName))) = do
    movieExists <- fmap isJust $ withDb $ runMaybe $ select $ do
        a <- each artistSchema
        where_ (a.name ==. lit aName)
        m <- do
            m <- each movieSchema
            where_ (m.artistPk ==. a.pk)
            where_ $ m.name ==. lit mName
            return m
        return m.uuid
    when movieExists $ throwError MovieAlreadyExists
guardUniqueMovieName _ = pure ()

guardUniqueExtraName :: (MonadDb m) => RegistrationDTO -> ExceptT RegistrationError m ()
guardUniqueExtraName (RegistrationDTO (PackageDTO _ pName _) _ (Reg.Extra (ExtraDTO eName _ _ _))) = do
    extraExists <- fmap isJust $ withDb $ runMaybe $ select $ do
        p <- each packageSchema
        where_ (p.name ==. lit pName)
        e <- do
            e <- each extraSchema
            where_ (e.packagePk ==. p.pk)
            where_ $ e.name ==. lit eName
            return e
        return e.uuid
    when extraExists $ throwError ExtraAlreadyExists
guardUniqueExtraName _ = pure ()

toRowValue :: FileDTO -> File Expr
toRowValue file =
    File
        { quality = Rel8.null
        , path = lit file.path
        , duration = Rel8.null
        , registeredAt = unsafeDefault
        , uuid = unsafeDefault
        , pk = unsafeDefault
        }
