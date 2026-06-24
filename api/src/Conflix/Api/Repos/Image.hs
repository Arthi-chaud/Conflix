module Conflix.Api.Repos.Image (getImageById, newImage, deleteImage) where

import Conflix.Api.Db.Models.Image (imageId, imageSchema)
import qualified Conflix.Api.Db.Models.Image as Db
import Conflix.Api.Models.Image (Image, ImageType)
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Repos.MonadDb
import Data.UUID
import Rel8

getImageById :: (MonadDb m) => UUID -> m (Maybe Image)
getImageById uuid = do
    mimage <- withDb $ runMaybe $ select $ do
        image <- each Db.imageSchema
        where_ (Db.imageId image ==. lit uuid)
        return image
    return $ toModel <$> mimage

newImage :: (MonadDb m) => ImageType -> m Image
newImage imageType =
    fmap toModel $
        withDb $
            run1 $
                insert $
                    Insert
                        { into = Db.imageSchema
                        , rows =
                            values
                                [ Db.Image
                                    unsafeDefault
                                    unsafeDefault
                                    (lit $ Enum imageType)
                                    Rel8.null
                                    Rel8.null
                                    Rel8.null
                                ]
                        , onConflict = Abort
                        , returning = Returning id
                        }

deleteImage :: (MonadDb m) => UUID -> m ()
deleteImage uuid =
    withDb $
        run_ $
            delete $
                Delete imageSchema (pure ()) (\_ img -> imageId img ==. lit uuid) NoReturning
