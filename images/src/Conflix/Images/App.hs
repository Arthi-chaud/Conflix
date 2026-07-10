module Conflix.Images.App (State (..), imgDir, AppM) where

import Control.Monad.Reader (ReaderT)
import Lens.Micro.TH
import Servant.Server (Handler)

newtype State = State {_imgDir :: FilePath}

makeLenses ''State

type AppM = ReaderT State Handler
