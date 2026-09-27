{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Client.Requests.Registration (
    submitMetadata,

    -- * Dtos
    Dto (..),
    VideoDto (..),
    ExtraDto (..),
    MovieDto (..),
    PackageDto (..),
    FileDto (..),

    -- * Response
    Response (..),
) where

import Conflix.Api.Client.Models.Enums
import Conflix.Api.Client.Requests.Internal
import Conflix.Api.Client.Type
import Control.Monad
import Data.Aeson ((.:))
import qualified Data.Aeson as Aeson
import qualified Data.Aeson.TH as Aeson
import qualified Data.Text as T
import Data.Time (UTCTime)
import Data.UUID (UUID)
import qualified Network.HTTP.Client as Http
import qualified Network.HTTP.Simple as Http

data Dto = Dto
    { package :: PackageDto
    , file :: FileDto
    , video :: VideoDto
    }
data VideoDto = Movie MovieDto | Extra ExtraDto
data MovieDto = MovieDto
    { name :: T.Text
    , artistName :: T.Text
    , movieType :: MovieType
    }

data ExtraDto = ExtraDto
    { name :: T.Text
    , index :: Maybe Int
    , artistName :: T.Text
    , extraType :: ExtraType
    }

newtype FileDto = FileDto {path :: T.Text}
data PackageDto = PackageDto
    { artistName :: T.Text
    , name :: T.Text
    , releaseDate :: Maybe UTCTime
    }
$( let
    dtos = [''Dto, ''MovieDto, ''ExtraDto, ''PackageDto, ''FileDto]
    opts =
        Aeson.defaultOptions
            { Aeson.fieldLabelModifier = Aeson.camelTo2 '_'
            }
    in
    concat <$> forM dtos (Aeson.deriveToJSON opts)
 )
instance Aeson.ToJSON VideoDto where
    toJSON = \case
        Movie m -> Aeson.toJSON m
        Extra e -> Aeson.toJSON e

submitMetadata :: Dto -> Api (Maybe Response)
submitMetadata dto = toApi $ \apiUrl logger -> do
    initReq <- Http.parseRequest (apiUrl <> "/register")
    let req = Http.setRequestBodyJSON dto initReq{Http.method = "POST"}
    jsonRequest logger req (pure . Just)

data Response = Response
    { packageArtistId :: UUID
    , videoArtistId :: UUID
    , videoId :: UUID
    , packageId :: UUID
    , fileId :: UUID
    }

instance Aeson.FromJSON Response where
    parseJSON = Aeson.withObject "Registration Response" $ \o -> do
        videoId <- o .: "video_id"
        fileId <- o .: "file_id"
        packageId <- do
            pA <- o .: "package"
            pA .: "id"
        packageArtistId <- do
            pA <- o .: "package_artist"
            pA .: "id"
        videoArtistId <- do
            vA <- o .: "video_artist"
            vA .: "id"
        return Response{..}
