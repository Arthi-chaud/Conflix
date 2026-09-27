{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Client.Requests.Internal (
    emptyResponseRequest,
    jsonRequest,
) where

import Conflix.Common.Logger
import Control.Exception (displayException)
import Control.Monad
import qualified Data.Aeson as Aeson
import qualified Data.Aeson.Types as Aeson
import qualified Network.HTTP.Client as Http
import qualified Network.HTTP.Simple as Http
import qualified Network.HTTP.Simple as HttpSimple

emptyResponseRequest :: Logger -> Http.Request -> IO ()
emptyResponseRequest logger req = do
    res <- HttpSimple.httpNoBody req
    let statusCode = Http.getResponseStatusCode res
    when (statusCode >= 400) $
        logBadRequest logger (Aeson.object ["status code" .= statusCode])

jsonRequest :: (Aeson.FromJSON a) => Logger -> Http.Request -> (a -> IO (Maybe b)) -> IO (Maybe b)
jsonRequest logger req action = do
    res <- Http.httpJSONEither req
    case Http.getResponseBody res of
        Left parseError -> Nothing <$ logJsonParseError parseError res
        Right json -> do
            if Http.getResponseStatusCode res >= 400
                then Nothing <$ logBadRequest logger json
                else case Aeson.parseEither Aeson.parseJSON json of
                    Right responseDto -> action responseDto
                    Left parseError -> Nothing <$ logResponseParseError parseError
  where
    logJsonParseError parseError res =
        logger
            LogAttention
            "Failed to parse API response"
            [ "error" .= displayException parseError
            , "status_code" .= Http.getResponseStatusCode res
            ]
    logResponseParseError parseError =
        logger
            LogAttention
            "Failed to parse registration response"
            ["error" .= parseError]

logBadRequest :: Logger -> Aeson.Value -> IO ()
logBadRequest logger json =
    logger
        LogAttention
        "Invalid or bad request"
        ["error" .= json]
