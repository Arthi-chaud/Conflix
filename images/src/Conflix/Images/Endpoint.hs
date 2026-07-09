module Conflix.Images.Endpoint (Endpoint, endpoint) where

import qualified Data.ByteString.Lazy as L
import Data.Swagger
import Data.UUID (UUID)
import Lens.Micro
import Servant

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

type Endpoint =
    (Capture "id" UUID :> Get '[JPEG] JPEGImage)

endpoint :: ServerT Endpoint Handler
endpoint = undefined
