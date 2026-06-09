module Conflix.Api.Models.Chapter (Chapter (..)) where

import qualified Conflix.Api.Db.Models as Db
import Conflix.Api.Models.Image
import Conflix.Api.Models.Includeable
import Conflix.Api.Models.Internal.FromDbModel
import Conflix.Api.Models.Internal.Utils
import Conflix.Api.Models.Movie
import Data.Aeson.TH
import Data.Int
import Data.Swagger (ToSchema)
import qualified Data.Text as T
import Data.UUID
import GHC.Generics

data Chapter = Chapter
    { chapterId :: UUID
    , chapterName :: T.Text
    , chapterThumbnail :: Maybe Image
    , chapterStartTime :: Int64
    , chapterEndTime :: Int64
    , chapterMovie :: Includeable Movie
    }
    deriving stock (Generic)

$(deriveToJSON defaultOptions{fieldLabelModifier = toSnakeCase . dropPrefix "chapter"} ''Chapter)

instance ToSchema Chapter

instance FromDbToModel (Db.Chapter Db.Result, Maybe Image, Maybe Movie) Chapter where
    toModel (Db.Chapter{..}, chapterThumbnail, movie) = Chapter{..}
      where
        chapterMovie = fromMaybe movie
