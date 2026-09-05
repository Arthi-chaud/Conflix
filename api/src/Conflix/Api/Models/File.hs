{-# LANGUAGE OverloadedLists #-}
{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.File (File (..), FileFilter (..), UpdateFile (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.VideoQuality (VideoQuality)
import Data.Aeson (FromJSON)
import Data.Data
import Data.Int
import Data.Swagger
import Data.Text
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics
import Lens.Micro
import qualified Rel8

data File = File
    { uuid :: UUID
    , path :: T.Text
    , quality :: Maybe VideoQuality
    , duration :: Maybe Int64
    , registeredAt :: UTCTime
    }
    deriving stock (Generic)

$(deriveRecordSerialiser ''File "")

data UpdateFile = UpdateFile
    { quality :: Maybe VideoQuality
    , duration :: Maybe Int64
    }
    deriving stock (Generic)

instance FromJSON UpdateFile

$(deriveRecordSerialiser ''UpdateFile "")

newtype FileFilter = Filter {directory :: Maybe Text} deriving stock (Eq, Show, Generic)

instance ToSchema FileFilter where
    declareNamedSchema _ = do
        let directorySchema = toSchema (Proxy :: Proxy Text) & (format ?~ "byte") & description ?~ "Base64-encoded path prefix to filter files by"
        return $
            NamedSchema (Just "FileFilter") $
                mempty
                    & type_ ?~ SwaggerObject
                    & properties
                        .~ [("directory", Inline directorySchema)]

instance FromDbToModel (Db.File Db.Result) File where
    toModel file = File{..}
      where
        Db.File{uuid, path, duration, registeredAt} = file
        quality = case file.quality of
            Nothing -> Nothing
            Just (Rel8.Enum q) -> Just q
