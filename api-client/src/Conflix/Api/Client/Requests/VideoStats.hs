module Conflix.Api.Client.Requests.VideoStats (
    submitVideoFileStats,
    Dto (..),
    VideoQuality (..),
) where

import Conflix.Api.Client.Requests.Internal
import Conflix.Api.Client.Type
import qualified Data.Aeson as Aeson
import qualified Data.Aeson.TH as Aeson
import Data.Maybe
import qualified Data.Text as T
import qualified Data.UUID as UUID
import qualified Network.HTTP.Client as Http
import qualified Network.HTTP.Simple as Http

data VideoQuality
    = K8
    | K4
    | K2
    | P1080
    | P720
    | P576
    | P480
    | P360
    | P240
    deriving stock (Eq, Show)

instance Aeson.ToJSON VideoQuality where
    toJSON q = Aeson.String $ T.pack $ case show q of
        'K' : ps -> ps ++ "k"
        'P' : ps -> ps ++ "p"
        _ -> error "Invalid quality"

data Dto = Dto
    { duration :: Int
    , quality :: Maybe VideoQuality
    }

$(Aeson.deriveToJSON Aeson.defaultOptions ''Dto)

submitVideoFileStats :: UUID.UUID -> Dto -> Api Bool
submitVideoFileStats fileId dto = toApi $ \apiUrl logger -> do
    initReq <- Http.parseRequest (apiUrl <> "/files/" <> UUID.toString fileId)
    let req = Http.setRequestBodyJSON dto initReq{Http.method = "PUT"}
    fromMaybe False <$> jsonRequest @Aeson.Object logger req (const $ pure $ Just True)
