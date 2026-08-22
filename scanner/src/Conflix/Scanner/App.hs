module Conflix.Scanner.App (AppM, State (..)) where

import Conflix.Common.Logger
import Conflix.Scanner.Path (PathMatchers)
import Conflix.Scanner.Tasks.Type
import Conflix.Scanner.Thumbnail.Type
import Control.Monad.IO.Class
import Control.Monad.Reader
import Servant

data State = MkState
    { logger :: Logger
    , pathMatchers :: PathMatchers
    , taskRunner :: TaskRunner
    , thumbnailJobRunner :: ThumbnailJobRunner
    , videoDir :: FilePath
    , apiUrl :: String
    }

type AppM = ReaderT State Handler

instance MonadLog AppM where
    logMessage lvl t v = do
        MkState{logger} <- ask
        liftIO $ logger lvl t v
