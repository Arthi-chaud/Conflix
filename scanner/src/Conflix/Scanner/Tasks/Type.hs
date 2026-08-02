module Conflix.Scanner.Tasks.Type (
    -- * Task
    Task (..),
) where

import Conflix.Scanner.Resources.ProgressUpdate.Type (ProgressUpdate)
import qualified Data.Text as T

data Task m = Task
    { name :: T.Text
    , run ::
        ProgressUpdate m ->
        m ()
    }
