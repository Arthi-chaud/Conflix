module Conflix.Scanner.App (AppM, State (..)) where

import Conflix.Common.Logger
import Conflix.Scanner.Path (PathMatchers)
import Conflix.Scanner.RootVideoDir
import Conflix.Scanner.Tasks.Type
import Conflix.Scanner.VideoProcessor.Type (VideoProcessorJobRunner)
import Control.Monad.IO.Class
import Control.Monad.Reader
import Servant

data State = MkState
    { logger :: Logger
    , pathMatchers :: PathMatchers
    , taskRunner :: TaskRunner
    , videoProcessor :: VideoProcessorJobRunner
    , videoDir :: RootVideoDir
    , apiUrl :: String
    }

type AppM = ReaderT State Handler

instance MonadLog AppM where
    logMessage lvl t v = do
        MkState{logger} <- ask
        liftIO $ logger lvl t v
