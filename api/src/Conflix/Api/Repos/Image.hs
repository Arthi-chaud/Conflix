module Conflix.Api.Repos.Image (getImageById, newImage, deleteImage, updateImage) where

import Conflix.Api.Db.Models.Image (imageId, imageSchema)
import qualified Conflix.Api.Db.Models.Image as Db
import Conflix.Api.Models.Image (Image, ImageType)
import qualified Conflix.Api.Models.Image as Model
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

updateImage :: (MonadDb m) => Image -> m Image
updateImage image =
    fmap toModel $
        withDb $
            run1 $
                update $
                    Update
                        { target = Db.imageSchema
                        , from = pure ()
                        , set = \_ row ->
                            row
                                { Db.imageBlurhash = maybe Rel8.null (Rel8.nullify . lit . Model.toText) $ Model.imageBlurhash image
                                , Db.imageColors = maybe Rel8.null (Rel8.nullify . lit . fmap (fromIntegral . Model.toWord32)) $ Model.imageColors image
                                , Db.imageAspectRatio = maybe Rel8.null (Rel8.nullify . lit) $ Model.imageAspectRatio image
                                }
                        , updateWhere = \_ img -> imageId img ==. lit (Model.imageId image)
                        , returning = Returning id
                        }

deleteImage :: (MonadDb m) => UUID -> m ()
deleteImage uuid =
    withDb $
        run_ $
            delete $
                Delete imageSchema (pure ()) (\_ img -> imageId img ==. lit uuid) NoReturning
