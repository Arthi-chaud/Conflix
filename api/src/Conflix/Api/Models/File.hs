module Conflix.Api.Models.File (File (..), UpdateFile (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.VideoQuality (VideoQuality)
import Data.Aeson (FromJSON)
import Data.Int
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics
import qualified Rel8

data File = File
    { uuid :: UUID
    , path :: T.Text
    , quality :: Maybe VideoQuality
    , duration :: Maybe Int64
    , registeredAt :: UTCTime
    }
    deriving (Generic)

$(deriveToJSONAndSchemaForRecord ''File "")

data UpdateFile = UpdateFile
    { quality :: Maybe VideoQuality
    , duration :: Maybe Int64
    }
    deriving stock (Generic)
    deriving (FromJSON)

$(deriveToJSONAndSchemaForRecord ''UpdateFile "")

instance FromDbToModel (Db.File Db.Result) File where
    toModel file = File{..}
      where
        Db.File{uuid, path, duration, registeredAt} = file
        quality = case file.quality of
            Nothing -> Nothing
            Just (Rel8.Enum q) -> Just q
