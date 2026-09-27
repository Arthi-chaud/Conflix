module Conflix.Api.Client.Requests.Chapter (
    Dto (..),
    submitChapter,
) where

import Conflix.Api.Client.Models.IdResponse
import Conflix.Api.Client.Requests.Internal
import Conflix.Api.Client.Type
import qualified Data.Aeson as Aeson
import qualified Data.Aeson.TH as Aeson
import qualified Data.Text as T
import Data.UUID (UUID)
import qualified Network.HTTP.Client as Http
import qualified Network.HTTP.Simple as Http

data Dto = Dto
    { name :: T.Text
    , startTime :: Int
    , endTime :: Int
    , movieId :: UUID
    }

$( Aeson.deriveToJSON
    ( Aeson.defaultOptions
        { Aeson.fieldLabelModifier = Aeson.camelTo2 '_'
        }
    )
    ''Dto
 )
submitChapter :: Dto -> Api (Maybe UUID)
submitChapter dto = toApi $ \apiUrl logger -> do
    initReq <- Http.parseRequest (apiUrl <> "/chapters")
    let req = Http.setRequestBodyJSON dto initReq{Http.method = "POST"}
    jsonRequest @IdResponse logger req (\c -> pure $ Just c.uuid)
