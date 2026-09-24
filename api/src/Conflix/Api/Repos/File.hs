{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Repos.File (
    createFile,
    getFileById,
    getFiles,
    updateFile,
    deleteFile,
    filterUnknownPaths,
) where

import Conflix.Api.Db.Class
import Conflix.Api.Db.Models (fileSchema)
import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.File
import qualified Conflix.Api.Models.File as Model
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Pagination
import Conflix.Api.Models.VideoQuality
import qualified Conflix.Api.Repos.Common as Repo
import Conflix.Api.Repos.Internal.Utils
import Data.Int
import Data.Maybe (fromMaybe)
import Data.Text
import qualified Data.Text as T
import Data.UUID
import Rel8

getFileById :: (MonadDb m) => UUID -> m (Maybe File)
getFileById uuid = do
    mfile <- withDb $ runMaybe $ select $ do
        file <- each Db.fileSchema
        where_ (file.uuid ==. lit uuid)
        return file
    return $ toModel <$> mfile

getFiles :: (MonadDb m) => FileFilter -> Pagination -> m [Model.File]
getFiles ffilter page = do
    files <- withDb $ run $ select $ getFiles_ ffilter page
    return $ toModel <$> files

getFiles_ ::
    FileFilter ->
    Pagination ->
    Query
        (Db.File Expr)
getFiles_ ffilter page = paginate (Just page) $ do
    file <- each fileSchema
    ifFilter (.directory) (Just ffilter) $ \directory -> do
        where_ $
            or_
                [ lit directory ==. file.path -- exact match
                , like
                    (lit (fromMaybe directory $ stripSuffix "/" directory) <> "/%") -- is parent dir
                    file.path
                ]
    return file

updateFile :: (MonadDb m) => UUID -> UpdateFile -> m (Maybe File)
updateFile uuid (UpdateFile mquality mduration) = do
    mfile <-
        withDb $
            Rel8.runMaybe $
                Rel8.update $
                    Update
                        { target = Db.fileSchema
                        , updateWhere = \_ file -> file.uuid ==. lit uuid
                        , set = const $ \file ->
                            file
                                { Db.quality = maybe file.quality (nullify . lit . Enum) mquality
                                , Db.duration = maybe file.duration (nullify . lit) mduration
                                }
                        , returning = Returning id
                        , from = pure ()
                        }
    return $ toModel <$> mfile

deleteFile :: (MonadDb m) => UUID -> m ()
deleteFile = Repo.delete fileSchema (.uuid)

createFile :: (MonadDb m) => T.Text -> Maybe VideoQuality -> Maybe Int64 -> m (Maybe (Db.File Result))
createFile path quality duration =
    withDb
        ( runMaybe $
            insert $
                Insert
                    { into = fileSchema
                    , onConflict = DoNothing Nothing
                    , rows =
                        values
                            [ Db.File
                                { quality = lit $ fmap Enum quality
                                , path = lit path
                                , duration = lit duration
                                , registeredAt = unsafeDefault
                                , uuid = unsafeDefault
                                , pk = unsafeDefault
                                }
                            ]
                    , returning = Returning id
                    }
        )

filterUnknownPaths :: (MonadDb m) => [Text] -> m [Text]
filterUnknownPaths [] = pure []
filterUnknownPaths paths = withDb $ run $ select $ do
    path <- values (lit <$> paths)
    absent $ do
        file <- each fileSchema
        where_ (file.path ==. path)
    return path
