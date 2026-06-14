module Conflix.Api.Models.Movie (Movie (..), MovieType (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Db.Models.Movie (MovieType (..))
import Conflix.Api.Models.Artist
import Conflix.Api.Models.File
import Conflix.Api.Models.Image (Image)
import Conflix.Api.Models.Includeable
import Conflix.Api.Models.Internal.FromDbToModel
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.Package
import Data.Aeson.TH
import Data.Swagger (ToSchema)
import qualified Data.Text as T
import Data.Time
import Data.UUID
import GHC.Generics
import qualified Rel8

data Movie = Movie
    { movieId :: UUID
    , movieName :: T.Text
    , movieType :: MovieType
    , movieRegisteredAt :: UTCTime
    , movieThumbnail :: Maybe Image
    , moviePackage :: Includeable Package
    , movieArtist :: Includeable Artist
    , movieFile :: Includeable File
    }
    deriving (Generic)

$(deriveToJSON defaultOptions{constructorTagModifier = toSnakeCase} ''MovieType)
instance ToSchema MovieType

$(deriveToJSONAndSchemaForRecord ''Movie "movie")

instance FromDbToModel (Db.Movie Db.Result, Maybe Image, Maybe Package, Maybe Artist, Maybe File) Movie where
    toModel (movie, movieThumbnail, package, artist, file) = Movie{..}
      where
        Db.Movie{movieId, movieName, movieRegisteredAt} = movie
        Rel8.Enum movieType = Db.movieType movie
        moviePackage = fromMaybe package
        movieArtist = fromMaybe artist
        movieFile = fromMaybe file
