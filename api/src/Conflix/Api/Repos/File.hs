module Conflix.Api.Repos.File (getFileById, updateFile) where

import Conflix.Api.App
import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.File (File (quality), UpdateFile (UpdateFile))
import Conflix.Api.Models.Internal.FromDbToModel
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
