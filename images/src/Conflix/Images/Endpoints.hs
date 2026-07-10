module Conflix.Images.Endpoints (Endpoints, endpoints) where

import Conflix.Common.BuildInfo
import Conflix.Common.Server (IndexResponse (..))
import Conflix.Common.Swagger (SwaggerTag)
import Control.Monad.IO.Class
import qualified Data.ByteString.Lazy as L
import Data.Swagger
import Data.UUID (UUID)
import Lens.Micro
import Servant hiding (Endpoints)

data JPEG

instance Accept JPEG where
    contentType _ = "image/jpeg"

instance MimeRender JPEG JPEGImage where
    mimeRender _ = toLBS

newtype JPEGImage = JPEGImage {toLBS :: L.ByteString}

instance ToSchema JPEGImage where
    declareNamedSchema _ =
        pure $
            NamedSchema (Just "Image") $
                mempty
                    & type_
                        ?~ SwaggerString
                    & format
                        ?~ "binary"

type Endpoints =
    (SwaggerTag "Index" :> Summary "Index endpoint. Provides build number" :> Get '[JSON] IndexResponse)
        :<|> SwaggerTag "Images" :> (Capture "id" UUID :> Get '[JPEG] JPEGImage)

endpoints :: ServerT Endpoints Handler
endpoints = index :<|> undefined

index :: Handler IndexResponse
index = IndexResponse "Welcome to Conflix's Image Server" <$> liftIO buildTagOrCommit
