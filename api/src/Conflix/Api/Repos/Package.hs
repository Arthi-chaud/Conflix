module Conflix.Api.Repos.Package (getPackageById, getPackages) where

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

getPackageById :: (MonadDb m) => UUID -> With Model.PackageInclude -> m (Maybe Model.Package)
getPackageById pid include = do
    mpackage <- withDb $ runMaybe $ select $ do
        package@(p, _, _, _) <- getPackages_ Nothing Nothing Nothing include
        where_ (packageId p ==. lit pid)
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
        , MaybeTable Expr (Artist Expr)
        )
getPackages_ pfilter msort mpage include = do
    package <- paginate mpage $ sortWith msort $ do
        package <- each packageSchema
        ifFilter Model.artist pfilter $ \artistId' -> do
            artistId <- Db.artistId <$> join_ artistSchema Db.artistPk (Db.packageArtistPk package)
            where_ (lit artistId' ==. artistId)
        return package
    poster <- includeImage package Model.PackagePoster Db.packagePosterPk
    banner <- includeImage package Model.PackageBanner Db.packageBannerPk
    artist <- includeArtist package
    return (package, poster, banner, artist)
  where
    includeImage package flag getter = joinIncludeM flag include imageSchema Db.imagePk (getter package)
    includeArtist = joinInclude Model.PackageArtist include artistSchema Db.artistPk . Db.packageArtistPk

packageToModel :: (Db.Package Result, Maybe (Maybe (Image Result)), Maybe (Maybe (Image Result)), Maybe (Artist Result)) -> Model.Package
packageToModel (p, mposter, mbanner, martist) =
    toModel
        ( p
        , fromMaybe $ toModelMaybe <$> mposter
        , fromMaybe $ toModelMaybe <$> mbanner
        , fromMaybe $ toModel <$> martist
        )

instance SortKey PackageSortingKey where
    type Table PackageSortingKey = Db.Package
    sort = \case
        Sort PackageName o -> Db.packageName >$< toOrder o
        Sort PackageAddDate o -> Db.packageRegisteredAt >$< toOrder o
        Sort PackageReleaseDate o -> Db.packageReleaseDate >$< nullsLast (toOrder o)
    defaultSort = Db.packagePk >$< asc
