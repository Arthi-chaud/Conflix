{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Models.Registration (
    -- * DTOs
    RegistrationDTO (..),
    PackageDTO (..),
    VideoDTO (..),
    toEither,
    FileDTO (..),
    ExtraDTO (..),
    MovieDTO (..),

    -- * Response
    RegistrationResponse (..),
    RegisteredItem (..),

    -- * Errors
    RegistrationError (..),
    fmtRegistrationError,
) where

import Conflix.Api.Models.Extra (ExtraType)
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.Movie (MovieType)
import Conflix.Api.Models.VideoQuality (VideoQuality)
import Control.Applicative ((<|>))
import Data.Aeson
import Data.Data
import Data.Int
import Data.OpenApi (HasOneOf (oneOf))
import qualified Data.OpenApi as OpenApi
import Data.Text (Text)
import Data.Time (UTCTime)
import Data.UUID (UUID)
import GHC.Generics
import Lens.Micro

data RegistrationError = FileAlreadyExists | InvalidFilePath | ExtraAlreadyExists | MovieAlreadyExists

fmtRegistrationError :: RegistrationError -> Text
fmtRegistrationError = \case
    FileAlreadyExists -> "A file with this path is already registered"
    MovieAlreadyExists -> "A movie with that name is already registered for that artist"
    ExtraAlreadyExists -> "An extra with that name is already registered for that package"
    InvalidFilePath -> "The file path must be absolute"

data RegistrationDTO = RegistrationDTO
    { package :: PackageDTO
    , file :: FileDTO
    , video :: VideoDTO
    }
    deriving stock (Generic)

data PackageDTO = PackageDTO
    { artistName :: Text
    , name :: Text
    , releaseDate :: Maybe UTCTime
    }
    deriving stock (Generic)

data FileDTO = FileDTO
    { path :: Text
    , quality :: Maybe VideoQuality
    , duration :: Maybe Int64
    }
    deriving stock (Generic)

data VideoDTO = Movie MovieDTO | Extra ExtraDTO deriving stock (Generic)

toEither :: VideoDTO -> Either MovieDTO ExtraDTO
toEither (Movie dto) = Left dto
toEither (Extra dto) = Right dto

data ExtraDTO = ExtraDTO
    { name :: Text
    , extraType :: ExtraType
    , index :: Maybe Int16
    , artistName :: Text
    }
    deriving stock (Generic)

data MovieDTO = MovieDTO
    { name :: Text
    , movieType :: MovieType
    , artistName :: Text
    }
    deriving stock (Generic)

deriveRecordParser ''FileDTO ""
deriveRecordParser ''ExtraDTO ""
deriveRecordParser ''MovieDTO ""
deriveRecordParser ''PackageDTO ""
deriveRecordParser ''RegistrationDTO ""

instance FromJSON VideoDTO where
    parseJSON o = (Movie <$> parseJSON o) <|> (Extra <$> parseJSON o)
instance OpenApi.ToSchema VideoDTO where
    declareNamedSchema _ = do
        movieSchema <- OpenApi.declareSchemaRef (Proxy :: Proxy MovieDTO)
        extraSchema <- OpenApi.declareSchemaRef (Proxy :: Proxy ExtraDTO)
        return $
            OpenApi.NamedSchema (Just "VideoDTO") $
                mempty & oneOf ?~ [movieSchema, extraSchema]

data RegisteredItem = RegisteredItem
    { uuid :: UUID
    , isNew :: Bool
    }
    deriving stock (Generic)

data RegistrationResponse = RegistrationResponse
    { fileId :: UUID
    , package :: RegisteredItem
    , packageArtist :: RegisteredItem
    , videoId :: UUID
    , videoArtist :: RegisteredItem
    }
    deriving stock (Generic)

deriveRecordSerialiser ''RegisteredItem ""
deriveRecordSerialiser ''RegistrationResponse ""
