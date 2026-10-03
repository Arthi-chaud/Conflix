module Conflix.Matcher.Match.Package (runPackageMatch) where

import Conflix.Api.Client.Models.Models
import qualified Conflix.Api.Client.Requests.Image as ApiImage
import qualified Conflix.Api.Client.Requests.Package as Api
import Conflix.Common.Logger
import Conflix.Matcher.Match.Type
import Conflix.Matcher.Providers.Tmdb
import qualified Conflix.Matcher.Providers.Tmdb as Tmdb
import Conflix.Matcher.Providers.Tmdb.Api as Tmdb
import Conflix.Matcher.Providers.Tmdb.Models
import qualified Conflix.Matcher.Providers.Tmdb.Models as Tmdb
import Control.Monad
import Control.Monad.Error.Class
import Control.Monad.Extra
import Control.Monad.Reader
import Data.Bifunctor
import Data.List (partition)
import Data.Maybe
import qualified Data.Text as T
import Data.Time
import Data.UUID

data PackageMatchResult = PackageMatchResult
    { description :: Maybe T.Text
    , poster :: Maybe Tmdb.Image
    , banner :: Maybe Tmdb.Image
    , logo :: Maybe Tmdb.Image
    , backdrop :: Maybe Tmdb.Image
    , rating :: Maybe Int
    , releaseDate :: Maybe UTCTime
    , tagline :: Maybe T.Text
    , tmdbId :: Tmdb.Id
    }

runPackageMatch :: UUID -> Match ()
runPackageMatch packageId = do
    tmdb <-
        lift (asks (.tmdbProvider))
            `catchMaybe` throwError ProviderDisabled
    package <- liftApi $ Api.getPackage packageId
    matchRes <- matchPackage package.name package.artist.name tmdb
    logMatchResult package.name matchRes

    forM_
        [ (matchRes.poster, package.poster, ApiImage.Poster)
        , (matchRes.logo, package.logo, ApiImage.Logo)
        , (matchRes.banner, package.banner, ApiImage.Banner)
        , (matchRes.backdrop, package.backdrop, ApiImage.Backdrop)
        ]
        $ \(mimage, existingImage, imageType) -> do
            let imageCanBePosted = maybe True (not . (.hasFile)) existingImage
            when imageCanBePosted $ whenJust mimage $ \img -> do
                whenJustM (liftIO $ tmdb.getImage img) $ \imageBytes ->
                    liftApi' $
                        ApiImage.submitImage $
                            ApiImage.Dto
                                { targetId = packageId
                                , targetType = ApiImage.Package
                                , imageType = imageType
                                , sourceFile = ApiImage.Bytes imageBytes
                                }
    whenJust matchRes.releaseDate $ \packageReleaseDate ->
        liftApi' $ Api.updatePackage packageId packageReleaseDate

    let dto =
            PackageMetadataDto
                { tmdbId = Just matchRes.tmdbId
                , description = matchRes.description
                , rating = matchRes.rating
                , tagline = matchRes.tagline
                }
    liftApi' $ Api.postPackageMetadata packageId dto

matchPackage :: T.Text -> T.Text -> Tmdb.Api -> Match PackageMatchResult
matchPackage artistName packageName tmdb = do
    movieHit <-
        liftIO
            ( Tmdb.filterSearchResults artistName packageName
                <$> tmdb.searchMovie artistName packageName
            )
            `catchMaybe` throwError NoMatchingResult
    movie <-
        liftIO (tmdb.getMovie movieHit.id)
            `catchMaybe` throwError ProviderFetchFailed
    let description = movie.overview
        tmdbId = movieHit.id
        poster = pickBestImage movie.images.posters
        logo = pickBestImage movie.images.logos
        rating = floor . (* 10) <$> movie.voteAverage
        (backdrop, banner) =
            bimap Tmdb.pickBestImage pickBestImage $
                partition (\i -> isNothing i.language) movie.images.backdrops
        releaseDate = flip UTCTime 0 <$> movie.releaseDate
        tagline = case movie.tagline of
            Nothing -> Nothing
            Just "" -> Nothing
            _ -> movie.tagline

    return PackageMatchResult{..}

logMatchResult :: T.Text -> PackageMatchResult -> Match ()
logMatchResult packageName res = do
    logger <- lift $ asks (.logger)
    liftIO $
        logger
            LogInfo
            "Matched Package"
            [ "name" .= packageName
            , "tmdb id" .= res.tmdbId
            , "description" .= isFoundOrMissing (.description)
            , "poster" .= isFoundOrMissing (.poster)
            , "banner" .= isFoundOrMissing (.banner)
            , "backdrop" .= isFoundOrMissing (.backdrop)
            , "logo" .= isFoundOrMissing (.logo)
            , "release date" .= isFoundOrMissing (.releaseDate)
            , "tagline" .= isFoundOrMissing (.tagline)
            ]
  where
    isFoundOrMissing :: (PackageMatchResult -> Maybe a) -> T.Text
    isFoundOrMissing f = if isJust (f res) then "found" else "not found" :: T.Text
