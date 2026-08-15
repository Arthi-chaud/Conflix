module Conflix.Api.Repos.Image (getImageById, getImageByFileId, newImage, deleteImage, updateImage) where

import Conflix.Api.Db.Class
import qualified Conflix.Api.Db.Models.File as Db
import qualified Conflix.Api.Db.Models.Image as Db
import Conflix.Api.Models.Image (Image, ImageType)
import qualified Conflix.Api.Models.Image as Model
import Conflix.Api.Models.Internal.FromDbToModel
import Data.Int
import Data.UUID
import Rel8

getImageById :: (MonadDb m) => UUID -> m (Maybe Image)
getImageById uuid = do
    mimage <- withDb $ runMaybe $ select $ do
        image <- each Db.imageSchema
        where_ (image.uuid ==. lit uuid)
        return image
    return $ toModel <$> mimage

getImageByFileId :: (MonadDb m) => UUID -> m (Maybe Image)
getImageByFileId uuid = do
    mimage <- withDb $ runMaybe $ select $ do
        image <- each Db.imageSchema
        file <- do
            file <- each Db.fileSchema
            where_ (file.uuid ==. lit uuid)
            return file
        where_ (nullify file.pk ==. image.file_pk)
        return image
    return $ toModel <$> mimage

newImage :: (MonadDb m) => ImageType -> Maybe Int64 -> m (Db.Image Result)
newImage imageType filePk =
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
                                (lit filePk)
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
                                { Db.blurhash = maybe Rel8.null (Rel8.nullify . lit . Model.toText) image.blurhash
                                , Db.colors = maybe Rel8.null (Rel8.nullify . lit . fmap (fromIntegral . Model.toWord32)) image.colors
                                , Db.aspectRatio = maybe Rel8.null (Rel8.nullify . lit) image.aspectRatio
                                }
                        , updateWhere = \_ img -> img.uuid ==. lit image.uuid
                        , returning = Returning id
                        }

deleteImage :: (MonadDb m) => UUID -> m ()
deleteImage uuid =
    withDb $
        run_ $
            delete $
                Delete Db.imageSchema (pure ()) (\_ img -> img.uuid ==. lit uuid) NoReturning
