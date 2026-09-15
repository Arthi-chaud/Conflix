module Conflix.Matcher.Providers.Discogs.Models (
    Id,

    -- * Search
    SearchResults (..),
    ArtistSearchResult (..),

    -- * Models
    Artist (..),
    Image (..),
) where

import Data.Aeson ((.:))
import qualified Data.Aeson as Aeson
import qualified Data.Text as T
import GHC.Generics

type Id = Int

newtype SearchResults a = Search
    { results :: [a]
    }
    deriving stock (Generic)
instance (Aeson.FromJSON a) => Aeson.FromJSON (SearchResults a)

data ArtistSearchResult = ArtistSearchResult
    { title :: T.Text
    , id :: Id
    }
    deriving stock (Generic)
instance Aeson.FromJSON ArtistSearchResult

data Image = Image {height :: Int, width :: Int, url :: T.Text}

instance Aeson.FromJSON Image where
    parseJSON = Aeson.withObject "Discogs Image" $ \obj ->
        Image
            <$> obj .: "height"
            <*> obj .: "width"
            <*> obj .: "resource_url"

data Artist = Artist
    { id :: Int
    , profile :: T.Text
    , images :: [Image]
    , uri :: T.Text
    }
    deriving stock (Generic)

instance Aeson.FromJSON Artist
