module Conflix.Api.Models.File (File (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.VideoQuality (VideoQuality)
import Data.Int
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics
import qualified Rel8

data File = File
    { fileId :: UUID
    , filePath :: T.Text
    , fileQuality :: VideoQuality
    , fileDuration :: Int64
    , fileRegisteredAt :: UTCTime
    }
    deriving (Generic)

$(deriveToJSONAndSchemaForRecord ''File "file")

instance FromDbToModel (Db.File Db.Result) File where
    toModel file = File{..}
      where
        Db.File{fileId, filePath, fileDuration, fileRegisteredAt} = file
        Rel8.Enum fileQuality = Db.fileQuality file
