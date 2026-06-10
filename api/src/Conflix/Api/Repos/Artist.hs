module Conflix.Api.Repos.Artist (getArtistById) where

import Conflix.Api.App
import Conflix.Api.Db.Models as Db
import qualified Conflix.Api.Models.Artist as Model
import Conflix.Api.Models.Internal.FromDbToModel (FromDbToModel (toModel))
import Data.Functor
import Data.UUID
import Rel8

getArtist_ :: Query (Db.Artist Expr, MaybeTable Expr (Db.Image Expr))
getArtist_ = do
    artist <- each artistSchema
    mimage <- optional $ do
        image <- each imageSchema
        where_ $ nullify (imagePk image) ==? artistImagePk artist
        return image
    return (artist, mimage)

getArtistById :: (MonadDb m) => UUID -> m (Maybe Model.Artist)
getArtistById aid = do
    martist <- withDb $ runMaybe $ select $ do
        (artist, mimage) <- getArtist_
        where_ (artistId artist ==. lit aid)
        return (artist, mimage)
    return $ martist <&> \(artist, mimage) -> toModel (artist, toModel <$> mimage)
