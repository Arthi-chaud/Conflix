module Conflix.Api.Repos.Image (getImageById) where

import Conflix.Api.App
import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Image (Image)
import Conflix.Api.Models.Internal.FromDbToModel
import Data.UUID
import Rel8

getImageById :: (MonadDb m) => UUID -> m (Maybe Image)
getImageById uuid = do
    mimage <- withDb $ runMaybe $ select $ do
        image <- each Db.imageSchema
        where_ (Db.imageId image ==. lit uuid)
        return image
    return $ toModel <$> mimage
