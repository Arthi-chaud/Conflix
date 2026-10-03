-- | Model's definitions + parsing was based on Blee's
module Conflix.Matcher.Providers.Tmdb.Models (
    Id,
    Page (..),
    MovieSearchResult (..),
    Movie (..),
    MovieImages (..),
    Image (..),
) where

import Control.Monad
import Data.Aeson ((.:), (.:?))
import qualified Data.Aeson as Aeson
import qualified Data.Aeson.TH as Aeson
import qualified Data.Text as T
import Data.Time (Day)

type Id = Int

newtype Page a = Page
    { results :: [a]
    }

data MovieSearchResult = MovieSearchResult
    { id :: Id
    , title :: T.Text
    }

data Movie = Movie
    { overview :: Maybe T.Text
    , title :: T.Text
    , tagline :: Maybe T.Text
    , voteAverage :: Maybe Double
    -- ^ Between 0 and 10
    , releaseDate :: Maybe Day
    , images :: MovieImages
    }

data MovieImages = MovieImages
    { backdrops :: [Image]
    , logos :: [Image]
    , posters :: [Image]
    }

data Image = Image
    { aspectRatio :: Double
    , height :: Int
    , width :: Int
    , voteCount :: Int
    , language :: Maybe String
    , -- \^ ISO-639-1 language code
      filePath :: T.Text
    }

instance Aeson.FromJSON Image where
    parseJSON = Aeson.withObject "TMDb Image" $ \obj -> do
        aspectRatio <- obj .: "aspect_ratio"
        width <- obj .: "width"
        height <- obj .: "height"
        voteCount <- obj .: "vote_count"
        language <- obj .:? "iso_639_1"
        filePath <- obj .: "file_path"
        return Image{..}

$( let
    dtos = [''MovieImages, ''Movie, ''MovieSearchResult, ''Page]
    opts =
        Aeson.defaultOptions
            { Aeson.fieldLabelModifier = Aeson.camelTo2 '_'
            }
    in
    concat <$> forM dtos (Aeson.deriveFromJSON opts)
 )
