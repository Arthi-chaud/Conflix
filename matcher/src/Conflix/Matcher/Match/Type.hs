module Conflix.Matcher.Match.Type (
    Match,
    MatchError (..),
    MatchState (..),
    runMatch,
    liftApi,
    liftApi',
    catchMaybe,
) where

import Conflix.Api.Client.Type
import Conflix.Common.Logger (Logger)
import qualified Conflix.Matcher.Providers.Discogs.Api as Discogs
import qualified Conflix.Matcher.Providers.Tmdb as Tmdb
import Control.Monad.Except
import Control.Monad.Reader

data MatchError = ProviderDisabled | ApiFetchFailed | NoMatchingResult | ProviderFetchFailed

type Match = ExceptT MatchError (ReaderT MatchState IO)

data MatchState = MatchState
    { apiUrl :: ApiUrl
    , logger :: Logger
    , discogsProvider :: Maybe Discogs.Api
    , tmdbProvider :: Maybe Tmdb.Api
    }

runMatch :: Match a -> MatchState -> IO (Either MatchError a)
runMatch m = runReaderT (runExceptT m)

-- | If 'Api' returns 'Nothing', throws an error
liftApi :: Api (Maybe a) -> Match a
liftApi api = ExceptT $ ReaderT $ \st ->
    maybe (Left ApiFetchFailed) Right <$> runApi api st.apiUrl st.logger

liftApi' :: Api a -> Match a
liftApi' api = ExceptT $ ReaderT $ \st -> Right <$> runApi api st.apiUrl st.logger

catchMaybe :: Match (Maybe a) -> Match a -> Match a
catchMaybe ma onErr =
    ma >>= \case
        Nothing -> onErr
        Just a -> pure a
