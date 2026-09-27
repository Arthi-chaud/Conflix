module Conflix.Scanner.Resources.Api.Type (Api (..), apiNoop) where

import qualified Conflix.Api.Client.Models.Page as ApiClient
import qualified Conflix.Api.Client.Requests.Chapter as Chapter
import qualified Conflix.Api.Client.Requests.File as ApiClient
import qualified Conflix.Api.Client.Requests.Image as Image
import qualified Conflix.Api.Client.Requests.Registration as Registration
import qualified Conflix.Api.Client.Requests.VideoStats as VideoStats
import qualified Data.Text as T
import Data.UUID

data Api m = Api
    { submitMetadata :: Registration.Dto -> m (Maybe Registration.Response)
    , getArtistIdByName :: T.Text -> m (Maybe UUID)
    , getPackageIdByName ::
        UUID ->
        -- \^ Id of the package's artist
        T.Text ->
        m (Maybe UUID)
    , submitImage :: Image.Dto -> m ()
    , filterUnknownPaths :: [T.Text] -> m (Maybe [T.Text])
    , submitVideoFileStats :: UUID -> VideoStats.Dto -> m Bool
    , submitChapter :: Chapter.Dto -> m (Maybe UUID)
    , getFiles :: ApiClient.Page -> m [ApiClient.File]
    , deleteFile :: UUID -> m ()
    , runHousekeeping :: m ()
    }

apiNoop :: (Applicative m) => Api m
apiNoop =
    Api
        (\_ -> pure Nothing)
        (\_ -> pure Nothing)
        (\_ _ -> pure Nothing)
        (const $ pure ())
        (const $ pure Nothing)
        (\_ _ -> pure False)
        (\_ -> pure Nothing)
        (\_ -> pure [])
        (const $ pure ())
        (pure ())
