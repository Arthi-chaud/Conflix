module Conflix.Api.Repos.Package (getPackageById, getPackages, updateFile) where

import Conflix.Api.App
import Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Includeable as I
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Package (PackageSortingKey (..))
import qualified Conflix.Api.Models.Package as Model
import Conflix.Api.Models.Pagination
import Conflix.Api.Models.Sort
import Conflix.Api.Repos.Internal.Utils
import Data.Functor.Contravariant
import Data.UUID
import Rel8
import qualified TupleTH as Tuple

getPackageById :: (MonadDb m) => UUID -> With Model.PackageInclude -> m (Maybe Model.Package)
getPackageById pid include = do
    mpackage <- withDb $ runMaybe $ select $ do
        package@(p, _, _, _, _, _, _) <- getPackages_ Nothing Nothing Nothing include
        where_ (p.uuid ==. lit pid)
        return package
    return $ packageToModel <$> mpackage

getPackages :: (MonadDb m) => Model.PackageFilter -> Sort PackageSortingKey -> Pagination -> With Model.PackageInclude -> m [Model.Package]
getPackages pfilter srt page include = do
    packages <- withDb $ run $ select $ getPackages_ (Just pfilter) (Just srt) (Just page) include
    return $ packageToModel <$> packages

getPackages_ ::
    Maybe Model.PackageFilter ->
    Maybe (Sort PackageSortingKey) ->
    Maybe Pagination ->
    With Model.PackageInclude ->
    Query
        ( Package Expr
        , MaybeTable Expr (MaybeTable Expr (Image Expr))
        , MaybeTable Expr (MaybeTable Expr (Image Expr))
        , MaybeTable Expr (MaybeTable Expr (Image Expr))
        , MaybeTable Expr (MaybeTable Expr (Image Expr))
        , MaybeTable Expr (Artist Expr)
        , MaybeTable Expr (MaybeTable Expr (PackageMetadata Expr))
        )
getPackages_ pfilter msort mpage include = do
    paginate mpage $ sortWith msort $(Tuple.proj 7 0) $ do
        package <- each packageSchema
        ifFilter (.artist) pfilter $ \artistId' -> do
            artistId <- (.uuid) <$> join_ artistSchema (.pk) package.artistPk
            where_ (lit artistId' ==. artistId)
        ifFilter (.name) pfilter $ \packageName -> do
            where_ (package.name ==. lit packageName)
        poster <- includeImage package Model.PackagePoster (.posterPk)
        banner <- includeImage package Model.PackageBanner (.bannerPk)
        logo <- includeImage package Model.PackageLogo (.logoPk)
        backdrop <- includeImage package Model.PackageBackdrop (.backdropPk)
        artist <- includeArtist package
        mmetadata <-
            joinIncludeM
                Model.PackageExternalMetadata
                include
                packageMetadataSchema
                (.packagePk)
                (nullify package.pk)
        return (package, poster, banner, logo, backdrop, artist, mmetadata)
  where
    includeImage package flag getter = joinIncludeM flag include imageSchema (.pk) (getter package)
    includeArtist = joinInclude Model.PackageArtist include artistSchema (.pk) . (.artistPk)

packageToModel ::
    ( Db.Package Result
    , Maybe (Maybe (Image Result))
    , Maybe (Maybe (Image Result))
    , Maybe (Maybe (Image Result))
    , Maybe (Maybe (Image Result))
    , Maybe (Artist Result)
    , Maybe (Maybe (PackageMetadata Result))
    ) ->
    Model.Package
packageToModel (p, mposter, mbanner, mlogo, mbackdrop, martist, mmetadata) =
    toModel
        ( p
        , fromMaybe $ toModelMaybe <$> mposter
        , fromMaybe $ toModelMaybe <$> mbanner
        , fromMaybe $ toModelMaybe <$> mlogo
        , fromMaybe $ toModelMaybe <$> mbackdrop
        , fromMaybe $ toModel <$> martist
        , fromMaybe $ toModelMaybe <$> mmetadata
        )

instance SortKey PackageSortingKey where
    type Table PackageSortingKey = Db.Package
    sort f = \case
        Sort PackageName o -> (.name) . f >$< toOrder o
        Sort PackageAddDate o -> (.registeredAt) . f >$< toOrder o
        Sort PackageReleaseDate o -> (.releaseDate) . f >$< nullsLast (toOrder o)
    defaultSort f = (.pk) . f >$< asc

updateFile :: (MonadDb m) => UUID -> Model.UpdatePackage -> m (Maybe Model.Package)
updateFile packageId dto =
    fmap (fmap toModel) <$> withDb $
        Rel8.runMaybe $
            Rel8.update $
                Update
                    { target = Db.packageSchema
                    , updateWhere = \_ package -> package.uuid ==. lit packageId
                    , set = const $ \package ->
                        package
                            { Db.releaseDate = maybe package.releaseDate (Rel8.nullify . lit) dto.releaseDate
                            }
                    , returning = Returning id
                    , from = pure ()
                    }
