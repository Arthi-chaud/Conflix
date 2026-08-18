module Conflix.Scanner.Resources.Api.IO (apiIO) where

import Conflix.Scanner.Resources.Api.Dto
import Conflix.Scanner.Resources.Api.Type
import Conflix.Scanner.Resources.Logger.Type
import Control.Exception (Exception (displayException))
import Data.Aeson.Types as Aeson
import Network.HTTP.Simple

type ApiUrl = String

apiIO :: Logger IO -> ApiUrl -> Api IO
apiIO logger apiUrl = Api{..}
  where
    -- TODO:
    getArtistIdByName artistName = pure Nothing
    getPackageIdByName artistId packageId = pure Nothing

    submitMetadata dto = do
        initReq <- parseRequest (apiUrl <> "/register")
        let req = setRequestBodyJSON dto.toValue $ setRequestMethod "POST" initReq
        res <- httpJSONEither req
        case getResponseBody res of
            Left parseError ->
                Nothing
                    <$ logger.logMessage
                        LogAttention
                        "Failed to parse API response"
                        ["error" .= displayException parseError, "status_code" .= getResponseStatusCode res]
            Right json -> do
                if getResponseStatusCode res /= 201
                    then
                        Nothing
                            <$ logger.logMessage
                                LogAttention
                                "Failed to push metadata to API"
                                ["error" .= json]
                    else do
                        case Aeson.parseEither parseJSON json of
                            Right responseDto -> return $ Just responseDto
                            Left parseError -> do
                                Nothing
                                    <$ logger.logMessage
                                        LogAttention
                                        "Failed to parse registration response"
                                        ["error" .= parseError]
