module Conflix.Api.Repos.File (getFileById, updateFile, filterUnknownPaths) where

import Conflix.Api.App
import Conflix.Api.Db.Models (fileSchema)
import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.File
import Conflix.Api.Models.Internal.FromDbToModel
import Data.Text
import Data.UUID
import Rel8

getFileById :: (MonadDb m) => UUID -> m (Maybe File)
getFileById uuid = do
    mfile <- withDb $ runMaybe $ select $ do
        file <- each Db.fileSchema
        where_ (file.uuid ==. lit uuid)
        return file
    return $ toModel <$> mfile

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

filterUnknownPaths :: (MonadDb m) => [Text] -> m [Text]
filterUnknownPaths [] = pure []
filterUnknownPaths paths = withDb $ run $ select $ do
    path <- values (lit <$> paths)
    absent $ do
        file <- each fileSchema
        where_ (file.path ==. path)
    return path
