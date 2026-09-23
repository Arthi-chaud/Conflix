{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE PolyKinds #-}
{-# LANGUAGE RankNTypes #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Conflix.Common.Server (
    onShutdown,
    errorFormatters,
    logRequest,
    swaggerDoc,
    IndexResponse (..),
    Error (..),
    mkError,
) where

import Conflix.Common.Logger
import Control.Monad
import Data.Aeson
import Data.ByteString.Char8 as BS
import Data.Data
import qualified Data.OpenApi as OpenApi
import Data.Scientific
import Data.Text
import Data.Text.Encoding
import GHC.Generics
import Lens.Micro
import Network.HTTP.Types.Status
import Network.Wai
import Servant
import Servant.API.ContentTypes
import Servant.OpenApi
import System.Posix (Handler (Catch), installHandler, sigINT)

onShutdown :: Logger -> IO () -> IO ()
onShutdown logMsg action = void $ installHandler sigINT (Catch go) Nothing
  where
    go = logMsg LogAttention "Shutting down..." [] >> action

errorFormatters :: ErrorFormatters
errorFormatters =
    defaultErrorFormatters
        { bodyParserErrorFormatter = const errorFormatter
        , urlParseErrorFormatter = const errorFormatter
        , notFoundErrorFormatter = (`errorFormatter` "Route not found")
        }
  where
    errorFormatter req err =
        let
            value = object ["error" .= err]
            accH = getAcceptHeader req
         in
            case handleAcceptH (Proxy :: Proxy '[JSON]) accH value of
                Nothing -> err400{errBody = BS.fromStrict $ BS.pack err}
                Just (ctypeH, body) ->
                    err400
                        { errBody = body
                        , errHeaders = [("Content-Type", BS.toStrict ctypeH)]
                        }

logRequest :: Request -> Status -> Logger -> IO ()
logRequest req st logMsg =
    logMsg
        LogTrace
        (decodeUtf8Lenient $ rawPathInfo req)
        [ "method" .= decodeUtf8Lenient (requestMethod req)
        , "query" .= decodeUtf8Lenient (rawQueryString req)
        , "status" .= scientific (fromIntegral $ statusCode st) 0
        , "agent" .= maybe Null (String . decodeUtf8Lenient) (requestHeaderUserAgent req)
        ]

-- TODO: When the server is run in prod, specify to swagger the base path
swaggerDoc :: forall endpoints. (HasOpenApi endpoints) => Text -> OpenApi.OpenApi
swaggerDoc appName =
    toOpenApi (Proxy :: Proxy endpoints)
        & OpenApi.info
            . OpenApi.title
            .~ appName

data IndexResponse = IndexResponse
    { message :: String
    , version :: String
    }
    deriving stock (Eq, Show, Generic)

instance ToJSON IndexResponse
instance OpenApi.ToSchema IndexResponse where
    declareNamedSchema proxy =
        OpenApi.genericDeclareNamedSchema OpenApi.defaultSchemaOptions proxy
            & mapped
                . OpenApi.schema
                . OpenApi.example
                ?~ toJSON (IndexResponse "Generic welcome message" "v0.0.1")

data Error = NotFound | Conflict | BadRequest | InternalError

mkError :: Error -> Text -> ServerError
mkError errEnum errStr = err{errBody = jsonBody, errHeaders = [jsonHeader]}
  where
    err = case errEnum of
        NotFound -> err404
        Conflict -> err409
        BadRequest -> err400
        InternalError -> err500
    jsonBody = encode $ object ["error" .= errStr]
    jsonHeader =
        ( "Content-Type"
        , "application/json"
        )
