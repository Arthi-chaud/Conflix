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
import qualified TupleTH as Tuple

getExtraById :: (MonadDb m) => UUID -> With ExtraInclude -> m (Maybe Model.Extra)
getExtraById mid include = do
    mextra <- withDb $ runMaybe $ select $ do
        extra@(e, _, _, _, _) <- getExtras_ Nothing Nothing Nothing include
        where_ (e.uuid ==. lit mid)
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
    paginate mpage $ sortWith msort $(Tuple.proj 5 0) $ do
        extra <- each extraSchema
        ifFilter (.package) efilter $ \packageId' -> do
            packageId <- (.uuid) <$> join_ packageSchema (.pk) extra.packagePk
            where_ (lit packageId' ==. packageId)
        ifFilter (.artist) efilter $ \artistId' -> do
            artistId <- (.uuid) <$> join_ artistSchema (.pk) extra.artistPk
            where_ (lit artistId' ==. artistId)
        ifFilter (.extra_type) efilter $ \type_ -> do
            where_ (lit (Enum type_) ==. Db.extraType extra)
        package <- joinInclude ExtraPackage include packageSchema (.pk) extra.packagePk
        thumbnail <- joinIncludeM ExtraThumbnail include imageSchema (.pk) extra.thumbnailPk
        artist <- ifWith ExtraArtist include $ do
            artistPk <- (.artistPk) <$> join_ packageSchema (.pk) extra.packagePk
            join_ artistSchema (.pk) artistPk
        file <- joinInclude ExtraFile include fileSchema (.pk) extra.filePk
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
    sort f = \case
        Sort ExtraName o -> (.name) . f >$< toOrder o
        Sort ExtraAddDate o -> (.registeredAt) . f >$< toOrder o
        Sort ExtraIndex o -> (.index) . f >$< nullsLast (toOrder o)
    defaultSort f = ((.pk) . f) >$< asc
