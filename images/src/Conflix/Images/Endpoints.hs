module Conflix.Images.Endpoints (Endpoints, endpoints) where

import Conflix.Common.BuildInfo
import Conflix.Common.Image (ImageQuality (Original), imagePath)
import Conflix.Common.OpenApi (OpenApiTag)
import Conflix.Common.Server (Error (NotFound), IndexResponse (..), mkError)
import Conflix.Images.App
import Control.Monad.IO.Class
import Data.Aeson (camelTo2)
import qualified Data.ByteString.Lazy as L
import Data.List (elemIndex)
import Data.OpenApi
import qualified Data.Text as T
import Data.UUID (UUID)
import Lens.Micro
import Lens.Micro.Mtl (view)
import Servant hiding (Endpoints)
import System.Directory

type Endpoints =
    (OpenApiTag "Index" :> Summary "Index endpoint. Provides build number" :> Get '[JSON] IndexResponse)
        :<|> (OpenApiTag "Images" :> (Capture "id" UUID :> Capture "quality" ImageQuality :> Get '[Webp] WebpImage))

endpoints :: ServerT Endpoints AppM
endpoints = index :<|> streamFile

index :: AppM IndexResponse
index = IndexResponse "Welcome to Conflix's Image Server" <$> liftIO buildTagOrCommit

streamFile :: UUID -> ImageQuality -> AppM WebpImage
streamFile uuid Original = do
    rootImgDir <- view imgDir
    let targetImage = imagePath rootImgDir uuid Original
    liftIO (doesFileExist targetImage) >>= \case
        True -> WebpImage <$> liftIO (L.readFile targetImage)
        False -> throwError $ mkError NotFound "Image not found"

instance FromHttpApiData ImageQuality where
    parseQueryParam squality = case elemIndex squality svalues of
        Just i -> pure $ toEnum i
        Nothing -> throwError "Invalid quality"
      where
        svalues = T.pack . camelTo2 '_' . show <$> enumFromTo @ImageQuality minBound maxBound

instance ToParamSchema ImageQuality where
    toParamSchema = genericToParamSchema defaultSchemaOptions{constructorTagModifier = camelTo2 '_'}

data Webp

instance Accept Webp where
    contentType _ = "image/webp"

instance MimeRender Webp WebpImage where
    mimeRender _ = toLBS

newtype WebpImage = WebpImage {toLBS :: L.ByteString}

instance ToSchema WebpImage where
    declareNamedSchema _ =
        pure $
            NamedSchema (Just "Image") $
                mempty
                    & type_
                        ?~ OpenApiString
                    & format
                        ?~ "binary"
