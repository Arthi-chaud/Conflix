module Conflix.Api.Client.Models.Models (
    Artist (..),
    Package (..),
    ArtistMetadataDto (..),
    PackageMetadataDto (..),
    Image (..),
) where

import Control.Monad
import qualified Data.Aeson as Aeson
import qualified Data.Aeson.TH as Aeson
import qualified Data.Text as T

data Artist = Artist {name :: T.Text, image :: Maybe Image}
data Package = Package
    { name :: T.Text
    , artist :: Artist
    , poster :: Maybe Image
    , banner :: Maybe Image
    , logo :: Maybe Image
    , backdrop :: Maybe Image
    }

newtype Image = Image {hasFile :: Bool}

data ArtistMetadataDto = ArtistMetadataDto
    { description :: Maybe T.Text
    , discogsId :: Maybe Int
    }

data PackageMetadataDto = PackageMetadataDto
    { description :: Maybe T.Text
    , tagline :: Maybe T.Text
    , rating :: Maybe Int
    -- ^ A number between 0 and 100
    , tmdbId :: Maybe Int
    }

$( let
    dtos = [''Image, ''Artist, ''Package]
    opts =
        Aeson.defaultOptions
            { Aeson.fieldLabelModifier = Aeson.camelTo2 '_'
            }
    in
    concat <$> forM dtos (Aeson.deriveFromJSON opts)
 )

$( let
    dtos = [''ArtistMetadataDto, ''PackageMetadataDto]
    opts =
        Aeson.defaultOptions
            { Aeson.fieldLabelModifier = Aeson.camelTo2 '_'
            }
    in
    concat <$> forM dtos (Aeson.deriveToJSON opts)
 )
