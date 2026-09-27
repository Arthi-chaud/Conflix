module Conflix.Scanner.Resources.Api.IO (apiIO) where

import qualified Conflix.Api.Client.Requests.Artist as ApiClient
import qualified Conflix.Api.Client.Requests.Chapter as ApiClient
import qualified Conflix.Api.Client.Requests.File as ApiClient
import qualified Conflix.Api.Client.Requests.Housekeeping as ApiClient
import qualified Conflix.Api.Client.Requests.Image as ApiClient
import qualified Conflix.Api.Client.Requests.Package as ApiClient
import qualified Conflix.Api.Client.Requests.Registration as ApiClient
import qualified Conflix.Api.Client.Requests.VideoStats as ApiClient
import qualified Conflix.Api.Client.Type as ApiClient
import Conflix.Scanner.Resources.Api.Type
import Conflix.Scanner.Resources.Logger.Type

type ApiUrl = String

apiIO :: Logger IO -> ApiUrl -> Api IO
apiIO logger apiUrl =
    Api
        { submitMetadata = withApi . ApiClient.submitMetadata
        , submitImage = withApi . ApiClient.submitImage
        , getArtistIdByName = withApi . ApiClient.getArtistIdByName
        , getPackageIdByName = \packageName artistId ->
            withApi $ ApiClient.getPackageIdByName packageName artistId
        , filterUnknownPaths = withApi . ApiClient.filterUnknownPaths
        , submitVideoFileStats = \fileId dto ->
            withApi $
                ApiClient.submitVideoFileStats fileId dto
        , submitChapter = withApi . ApiClient.submitChapter
        , getFiles = withApi . ApiClient.getFiles
        , deleteFile = withApi . ApiClient.deleteFile
        , runHousekeeping = withApi ApiClient.runHousekeeping
        }
  where
    withApi :: ApiClient.Api a -> IO a
    withApi f = ApiClient.runApi f apiUrl logger.logMessage
