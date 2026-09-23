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
        :<|> (OpenApiTag "Images" :> (Capture "id" UUID :> Capture "quality" ImageQuality :> Get '[JPEG] JPEGImage))

endpoints :: ServerT Endpoints AppM
endpoints = index :<|> streamFile

index :: AppM IndexResponse
index = IndexResponse "Welcome to Conflix's Image Server" <$> liftIO buildTagOrCommit

streamFile :: UUID -> ImageQuality -> AppM JPEGImage
streamFile uuid Original = do
    rootImgDir <- view imgDir
    let targetImage = imagePath rootImgDir uuid Original
    liftIO (doesFileExist targetImage) >>= \case
        True -> JPEGImage <$> liftIO (L.readFile targetImage)
        False -> throwError $ mkError NotFound "Image not found"

instance FromHttpApiData ImageQuality where
    parseQueryParam squality = case elemIndex squality svalues of
        Just i -> pure $ toEnum i
        Nothing -> throwError "Invalid quality"
      where
        svalues = T.pack . camelTo2 '_' . show <$> enumFromTo @ImageQuality minBound maxBound

instance ToParamSchema ImageQuality where
    toParamSchema = genericToParamSchema defaultSchemaOptions{constructorTagModifier = camelTo2 '_'}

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
                        ?~ OpenApiString
                    & format
                        ?~ "binary"
