module Conflix.Api.Repos.File (getFileById) where

import Conflix.Api.App
import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.File (File)
import Conflix.Api.Models.Internal.FromDbToModel
import Data.UUID
import Rel8

getFileById :: (MonadDb m) => UUID -> m (Maybe File)
getFileById uuid = do
    mfile <- withDb $ runMaybe $ select $ do
        file <- each Db.fileSchema
        where_ (Db.fileId file ==. lit uuid)
        return file
    return $ toModel <$> mfile
