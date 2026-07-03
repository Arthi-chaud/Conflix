module Conflix.Api.Endpoints (Endpoints, endpoints) where

import Conflix.Api.App
import qualified Conflix.Api.Endpoints.Artist as Artist
import qualified Conflix.Api.Endpoints.Chapter as Chapter
import qualified Conflix.Api.Endpoints.Extra as Extra
import qualified Conflix.Api.Endpoints.File as File
import qualified Conflix.Api.Endpoints.Housekeeping as Housekeeping
import qualified Conflix.Api.Endpoints.Image as Image
import qualified Conflix.Api.Endpoints.Index as Index
import qualified Conflix.Api.Endpoints.Movie as Movie
import qualified Conflix.Api.Endpoints.Package as Package
import qualified Conflix.Api.Endpoints.Registration as Registration
import Servant hiding (Endpoints)

type Endpoints =
    Index.API
        :<|> Artist.API
        :<|> Image.API
        :<|> File.API
        :<|> Package.API
        :<|> Movie.API
        :<|> Chapter.API
        :<|> Extra.API
        :<|> Registration.API
        :<|> Housekeeping.API

endpoints :: Servant.ServerT Endpoints AppM
endpoints =
    Index.endpoints
        :<|> Artist.endpoints
        :<|> Image.endpoints
        :<|> File.endpoints
        :<|> Package.endpoints
        :<|> Movie.endpoints
        :<|> Chapter.endpoints
        :<|> Extra.endpoints
        :<|> Registration.endpoints
        :<|> Housekeeping.endpoints
