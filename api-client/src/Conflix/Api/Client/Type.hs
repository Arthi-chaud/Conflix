module Conflix.Api.Client.Type (Api, runApi, toApi, ApiUrl) where

import Conflix.Common.Logger

type ApiUrl = String

newtype Api a = Api {runApi :: ApiUrl -> Logger -> IO a}

toApi :: (ApiUrl -> Logger -> IO a) -> Api a
toApi = Api
