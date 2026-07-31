module Conflix.Scanner.Tasks.Type (
    -- * Task
    Task (..),

    -- * Progress
    TaskProgress (..),
    initTaskProgress,
    --- * Lenses
    percent,
    currentItemName,
    processedCount,
) where

import qualified Data.Text as T
import Data.Word (Word32, Word8)
import Lens.Micro.TH

-- | Progress of a task
data TaskProgress = TaskProgress
    { _percent :: Maybe Word8
    -- ^ Percentage of progress of the task
    , _currentItemName :: Maybe T.Text
    -- ^ Name of the current item being processed
    , _processedCount :: Maybe Word32
    -- ^ Number of processed items so far
    }

initTaskProgress :: TaskProgress
initTaskProgress = TaskProgress Nothing Nothing Nothing

makeLenses ''TaskProgress

data Task = Task
    { name :: T.Text
    , run ::
        -- To update the progress of the task
        (TaskProgress -> IO ()) ->
        IO ()
    }
