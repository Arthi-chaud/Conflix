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

import Data.Aeson as Aeson
import Data.Swagger.Schema as Swagger
import qualified Data.Text as T
import Data.Word (Word32, Word8)
import GHC.Generics (Generic)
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
    deriving (Generic)

instance ToJSON TaskProgress where
    toEncoding =
        genericToEncoding
            defaultOptions
                { Aeson.fieldLabelModifier = camelTo2 '_' . drop 1
                }
instance ToSchema TaskProgress where
    declareNamedSchema =
        genericDeclareNamedSchema
            defaultSchemaOptions
                { Swagger.fieldLabelModifier = camelTo2 '_' . drop 1
                }

initTaskProgress :: TaskProgress
initTaskProgress = TaskProgress Nothing Nothing Nothing

makeLenses ''TaskProgress

data Task m = Task
    { name :: T.Text
    , run ::
        -- To update the progress of the task
        (TaskProgress -> IO ()) ->
        m ()
    }
