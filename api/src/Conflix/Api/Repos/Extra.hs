module Conflix.Api.Repos.Extra (getExtraById, getExtras) where

import Conflix.Api.App
import Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Extra
import qualified Conflix.Api.Models.Extra as Model
import Conflix.Api.Models.Includeable as I
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Pagination
import Conflix.Api.Models.Sort
import Conflix.Api.Repos.Internal.Utils
import Data.Functor.Contravariant
import Data.UUID
import Rel8

getExtraById :: (MonadDb m) => UUID -> With ExtraInclude -> m (Maybe Model.Extra)
getExtraById mid include = do
    mextra <- withDb $ runMaybe $ select $ do
        extra@(m, _, _, _, _) <- getExtras_ Nothing Nothing Nothing include
        where_ (Db.extraId m ==. lit mid)
        return extra
    return $ extraToModel <$> mextra

getExtras :: (MonadDb m) => ExtraFilter -> Sort ExtraSortingKey -> Pagination -> With ExtraInclude -> m [Model.Extra]
getExtras mfilter srt page include = do
    extras <- withDb $ run $ select $ getExtras_ (Just mfilter) (Just srt) (Just page) include
    return $ extraToModel <$> extras

getExtras_ ::
    Maybe ExtraFilter ->
    Maybe (Sort ExtraSortingKey) ->
    Maybe Pagination ->
    With ExtraInclude ->
    Query
        ( Db.Extra Expr
        , MaybeTable Expr (MaybeTable Expr (Image Expr))
        , MaybeTable Expr (Package Expr)
        , MaybeTable Expr (Artist Expr)
        , MaybeTable Expr (File Expr)
        )
getExtras_ efilter msort mpage include = do
    extra <- paginate mpage $ sortWith msort $ do
        extra <- each extraSchema
        ifFilter Model.package efilter $ \packageId' -> do
            packageId <- Db.packageId <$> join_ packageSchema Db.packagePk (Db.extraPackagePk extra)
            where_ (lit packageId' ==. packageId)
        ifFilter Model.artist efilter $ \artistId' -> do
            artistId <- Db.artistId <$> join_ artistSchema Db.artistPk (Db.extraArtistPk extra)
            where_ (lit artistId' ==. artistId)
        ifFilter Model.extra_type efilter $ \type_ -> do
            where_ (lit (Enum type_) ==. Db.extraType extra)
        return extra
    package <- joinInclude ExtraPackage include packageSchema Db.packagePk (Db.extraPackagePk extra)
    thumbnail <- joinIncludeM ExtraThumbnail include imageSchema Db.imagePk (Db.extraThumbnailPk extra)
    artist <- ifWith ExtraArtist include $ do
        artistPk <- Db.packageArtistPk <$> join_ packageSchema Db.packagePk (Db.extraPackagePk extra)
        join_ artistSchema Db.artistPk artistPk
    file <- joinInclude ExtraFile include fileSchema Db.filePk (Db.extraFilePk extra)
    return (extra, thumbnail, package, artist, file)

extraToModel :: (Db.Extra Result, Maybe (Maybe (Image Result)), Maybe (Package Result), Maybe (Artist Result), Maybe (File Result)) -> Model.Extra
extraToModel (p, mthumbnail, mpackage, martist, mfile) =
    toModel
        ( p
        , fromMaybe $ toModelMaybe <$> mthumbnail
        , fromMaybe $ toModel <$> mpackage
        , fromMaybe $ toModel <$> martist
        , fromMaybe $ toModel <$> mfile
        )

instance SortKey ExtraSortingKey where
    type Table ExtraSortingKey = Db.Extra
    sort = \case
        Sort ExtraName o -> Db.extraName >$< toOrder o
        Sort ExtraAddDate o -> Db.extraRegisteredAt >$< toOrder o
        Sort ExtraIndex o -> Db.extraIndex >$< toOrder o
    defaultSort = Db.extraPk >$< asc
