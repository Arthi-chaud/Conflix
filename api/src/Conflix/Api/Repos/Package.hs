module Conflix.Api.Repos.Package (getPackageById, getPackages) where

import Conflix.Api.App
import Conflix.Api.Db.Models as Db
import qualified Conflix.Api.Models.Image as Model
import Conflix.Api.Models.Includeable as I
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Package (PackageSortingKey (..))
import qualified Conflix.Api.Models.Package as Model
import Conflix.Api.Models.Pagination
import Conflix.Api.Models.Sort
import Conflix.Api.Repos.Internal.Utils
import Data.Functor
import Data.Functor.Contravariant
import Data.UUID
import Rel8

getPackageById :: (MonadDb m) => UUID -> With Model.PackageInclude -> m (Maybe Model.Package)
getPackageById pid include = do
    mpackage <- withDb $ runMaybe $ select $ do
        package@(p, _, _, _) <- getPackages_ Nothing Nothing include
        where_ (packageId p ==. lit pid)
        return package
    return $ packageToModel <$> mpackage

getPackages :: (MonadDb m) => Sort PackageSortingKey -> Pagination -> With Model.PackageInclude -> m [Model.Package]
getPackages srt page include = do
    packages <- withDb $ run $ select $ getPackages_ (Just srt) (Just page) include
    return $ packageToModel <$> packages

getPackages_ ::
    Maybe (Sort PackageSortingKey) ->
    Maybe Pagination ->
    With Model.PackageInclude ->
    Query
        ( Package Expr
        , MaybeTable Expr (MaybeTable Expr (Image Expr))
        , MaybeTable Expr (MaybeTable Expr (Image Expr))
        , MaybeTable Expr (Artist Expr)
        )
getPackages_ msort mpage include = do
    package <- paginate mpage $ sortWith msort $ each packageSchema
    poster <- includeImage package Model.PackagePoster packagePosterPk
    banner <- includeImage package Model.PackageBanner packageBannerPk
    artist <- includeIf Model.PackageArtist include $ do
        artist <- each artistSchema
        where_ $ artistPk artist ==. packageArtistPk package
        return artist
    return (package, poster, banner, artist)
  where
    includeImage package flag getter = includeIf flag include $ optional $ do
        image <- each imageSchema
        where_ $ nullify (imagePk image) ==? getter package
        return image

packageToModel :: (Db.Package Result, Maybe (Maybe (Image Result)), Maybe (Maybe (Image Result)), Maybe (Artist Result)) -> Model.Package
packageToModel (p, mposter, mbanner, martist) =
    toModel
        ( p
        , fromMaybe $ toModelMaybe <$> mposter
        , fromMaybe $ toModelMaybe <$> mbanner
        , fromMaybe $ martist <&> (toModel . (,NotIncluded :: Includeable (Maybe Model.Image)))
        )

instance SortKey PackageSortingKey where
    type Table PackageSortingKey = Db.Package
    sort = \case
        Sort PackageName o -> Db.packageName >$< toOrder o
        Sort PackageAddDate o -> Db.packageRegisteredAt >$< toOrder o
        Sort PackageReleaseDate o -> Db.packageReleaseDate >$< nullsLast (toOrder o)
    defaultSort = Db.packagePk >$< asc
