{-# LANGUAGE OverloadedStrings #-}

module Conflix.Api.Error (mkError, Error (..)) where

import Data.Aeson (encode, object, (.=))
import Servant.Server

data Error = NotFound | BadRequest | InternalError

mkError :: Error -> String -> ServerError
mkError errEnum errStr = err{errBody = jsonBody, errHeaders = [jsonHeader]}
  where
    err = case errEnum of
        NotFound -> err404
        BadRequest -> err400
        InternalError -> err500
    jsonBody = encode $ object ["error" .= errStr]
    jsonHeader =
        ( "Content-Type"
        , "application/json"
        )
