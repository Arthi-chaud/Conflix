{- HLINT ignore "Redundant id" -}
module Conflix.Matcher.Match.Artist (runArtistMatch, matchArtist) where

import Conflix.Api.Client.Models.Models as Api
import Conflix.Api.Client.Requests.Artist as Api
import Conflix.Api.Client.Requests.Image as ApiImage
import Conflix.Common.Logger
import Conflix.Matcher.Match.Type
import Conflix.Matcher.Providers.Discogs as Discogs
import Conflix.Matcher.Providers.Discogs.Models
import qualified Conflix.Matcher.Providers.Discogs.Models as Discogs
import Control.Monad
import Control.Monad.Error.Class
import Control.Monad.Extra (whenJust)
import Control.Monad.Reader
import Data.Functor
import Data.Maybe (isJust)
import qualified Data.Text as T
import Data.UUID

data ArtistMatchResult = ArtistMatchResult
    { description :: Maybe T.Text
    , image :: Maybe Discogs.Image
    , discogsId :: Discogs.Id
    }

runArtistMatch :: UUID -> Match ()
runArtistMatch artistId = do
    artist <- liftApi $ Api.getArtist artistId
    matchRes <- matchArtist artist.name
    logMatchResult artist.name matchRes

    when (artistImageCanBePosted artist) $ do
        imageBs <- do
            mdiscogs <- lift $ asks (.discogsProvider)
            case liftA2 (,) matchRes.image mdiscogs of
                Nothing -> pure Nothing
                Just (img, discogs) -> liftIO $ discogs.getImage img
        whenJust imageBs $ \img ->
            liftApi' $
                ApiImage.submitImage $
                    ApiImage.Dto
                        { targetId = artistId
                        , targetType = ApiImage.Artist
                        , imageType = ApiImage.ArtistAvatar
                        , sourceFile = ApiImage.Bytes img
                        }

    let dto = ArtistMetadataDto{discogsId = Just matchRes.discogsId, description = matchRes.description}
    liftApi' $ Api.postArtistMetadata artistId dto

matchArtist :: T.Text -> Match ArtistMatchResult
matchArtist artistName = do
    discogs <-
        lift (asks (.discogsProvider))
            `catchMaybe` throwError ProviderDisabled
    matchingArtist <-
        ( liftIO (discogs.searchArtist artistName)
            <&> Discogs.filterSearchResults artistName
        )
            `catchMaybe` throwError NoMatchingResult
    discogsArtist <-
        liftIO (discogs.getArtist matchingArtist.id)
            `catchMaybe` throwError ProviderFetchFailed
    let description = Discogs.artistDescription discogsArtist
        image = Discogs.getArtistImage discogsArtist
        discogsId = discogsArtist.id
    return $ ArtistMatchResult{..}

logMatchResult :: T.Text -> ArtistMatchResult -> Match ()
logMatchResult artistName res = do
    logger <- lift $ asks (.logger)
    liftIO $
        logger
            LogInfo
            "Matched Artist"
            [ "artist name" .= artistName
            , "discogs id" .= res.discogsId
            , "avatar" .= if isJust res.image then ("found" :: T.Text) else "not found"
            , "description" .= if isJust res.description then ("found" :: T.Text) else "not found"
            ]

artistImageCanBePosted :: Api.Artist -> Bool
artistImageCanBePosted artist = case artist.image of
    Nothing -> True
    Just (Api.Image{hasFile}) -> not hasFile
