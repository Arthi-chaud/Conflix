module Conflix.Api.Models.File (File (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Internal.FromDbModel
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.VideoQuality (VideoQuality)
import Data.Aeson.TH
import Data.Int
import Data.Swagger (ToSchema)
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics

data File = File
    { fileId :: UUID
    , filePath :: T.Text
    , fileQuality :: VideoQuality
    , fileDuration :: Int64
    , fileRegisteredAt :: UTCTime
    }
    deriving (Generic)

$(deriveToJSON defaultOptions{fieldLabelModifier = toSnakeCase . dropPrefix "file"} ''File)

instance ToSchema File

instance FromDbToModel (Db.File Db.Result) File where
    toModel Db.File{..} = File{..}
