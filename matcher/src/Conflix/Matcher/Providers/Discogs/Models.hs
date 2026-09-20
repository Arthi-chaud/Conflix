module Conflix.Matcher.Providers.Discogs.Models (
    Id,

    -- * Search
    SearchResults (..),
    ArtistSearchResult (..),

    -- * Models
    Artist (..),
    Image (..),
) where

import Data.Aeson ((.:), (.:?))
import qualified Data.Aeson as Aeson
import qualified Data.Aeson.TH as Aeson
import Data.Functor
import qualified Data.Text as T

type Id = Int

newtype SearchResults a = Search
    { results :: [a]
    }

$(Aeson.deriveFromJSON Aeson.defaultOptions ''SearchResults)

data ArtistSearchResult = ArtistSearchResult
    { title :: T.Text
    , id :: Id
    }

$(Aeson.deriveFromJSON Aeson.defaultOptions ''ArtistSearchResult)

data Image = Image
    { height :: Int
    , width :: Int
    , url :: T.Text
    }

instance Aeson.FromJSON Image where
    parseJSON = Aeson.withObject "Discogs Image" $ \obj ->
        Image
            <$> obj .: "height"
            <*> obj .: "width"
            <*> obj .: "resource_url"

data Artist = Artist
    { id :: Int
    , profile :: Maybe T.Text
    , images :: [Image]
    }

instance Aeson.FromJSON Artist where
    parseJSON = Aeson.withObject "Discogs Artist" $ \obj ->
        Artist
            <$> obj .: "id"
            <*> (obj .:? "profile_plaintext" <&> fmap (T.replace "\r\n" "\n"))
            <*> obj .: "images"
