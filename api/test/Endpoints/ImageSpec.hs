{-# LANGUAGE OverloadedStrings #-}

module Endpoints.ImageSpec (spec) where

import qualified Conflix.Api.Db.Models
import Conflix.Api.Models.Image (ImageType (..))
import Conflix.Api.Models.ImageUpload (ImageUploadTarget (Artist))
import Control.Concurrent (threadDelay)
import Control.Monad
import Control.Monad.Reader
import Data.Aeson.Types
import qualified Data.ByteString.Builder as BB
import qualified Data.ByteString.Char8 as BS
import qualified Data.ByteString.Lazy as LBS
import Data.Maybe (isJust)
import qualified Data.Text as T
import Data.Text.Encoding (encodeUtf8)
import Data.UUID
import qualified Data.UUID as UUID
import Models
import Network.HTTP.Types (methodPost)
import Network.Wai
import Network.Wai.Test
import Seed.Default
import SetupApp
import System.Directory (doesPathExist)
import System.Environment (lookupEnv)
import Test.Hspec
import Test.Hspec.Wai
import Test.Hspec.Wai.Internal
import Utils

spec :: Spec
spec = withApp defaultRepo $ do
    describe "Get image" $ do
        it "Should return image info" $ do
            image <- artist1Image <$> getState
            res <- get ("/images/" <> UUID.toASCIIBytes image.uuid)
            statusShouldBe200 res
            decodeJSONResObject res >>= (`shouldBeImageModel` image)

        describe "Errors" $ do
            it "Should return 404" $ do
                get ("/images/" <> UUID.toASCIIBytes UUID.nil) `shouldRespondWith` 404

    describe "Post Image" $ do
        it "Should save image and compute stats" $ do
            aId <- (.uuid) . artist1 <$> getState
            res <- postImage aId Artist Avatar "artwork.jpeg"
            statusShouldBe201 res
            img <- decodeJSONResObject res
            imgId <- parse_ $ img .: "id"
            img .: "colors" `shouldParse` Null
            img .: "blurhash" `shouldParse` Null
            img .: "aspect_ratio" `shouldParse` Null
            img .: "type" `shouldParse` String "avatar"
            img .: "has_file" `shouldParse` Bool True

            ares <- get ("/artists/" <> UUID.toASCIIBytes aId <> "?with=image")
            artist <- decodeJSONResObject ares
            ((artist .: "image") >>= flip (.:) "id") `shouldParse` String imgId

            liftIO $ do
                -- NOTE: On CI, image processing takes longer, so let's freeze the main thread just a bit
                isCI <- isJust <$> lookupEnv "CI"
                when isCI $ threadDelay 2000000
            img2 <- get ("/images/" <> encodeUtf8 imgId) >>= decodeJSONResObject
            img2 .: "aspect_ratio" `shouldParse` Number 1
            img2 .: "blurhash" `shouldParse` String "UBE{ah-:8w%04V%K.R%e4oRk-pWE_2RRIBR*"
            img2 .: "colors" `shouldParse` (String <$> ["#887733", "#534221", "#becbaa", "#f0e0c", "#aca65d"])

            liftSpec $ doesPathExist ("./test/data/img/" <> T.unpack imgId <> "/original.webp") `shouldReturn` True

postImage :: UUID -> ImageUploadTarget -> ImageType -> FilePath -> WaiSession st SResponse
postImage rId rType imageType imagePath = WaiSession $ do
    imageBytes <- liftIO $ BS.readFile ("./test/assets/" <> imagePath)
    lift $
        srequest $
            SRequest
                ( setPath
                    ( defaultRequest
                        { requestMethod = methodPost
                        , requestHeaders =
                            [
                                ( "Content-Type"
                                , "multipart/form-data; boundary=" <> boundary
                                )
                            ]
                        }
                    )
                    "/images"
                )
                (multipartBody imageBytes)
  where
    boundary :: BS.ByteString
    boundary = "------------------------wai-test-boundary"
    camel :: (Show a) => a -> BS.ByteString
    camel = BS.pack . camelTo2 '_' . show

    -- NOTE: Thanks ChatGPT. Network.Wai does not providefunctions to build form data request
    multipartBody :: BS.ByteString -> LBS.ByteString
    multipartBody imageBytes =
        BB.toLazyByteString $
            field "resource_type" (camel rType)
                <> field "resource_id" (toASCIIBytes rId)
                <> field "image_type" (camel imageType)
                <> field "image_path" (BS.pack imagePath)
                <> file
                    "image"
                    (BS.pack imagePath)
                    "image/jpeg"
                    imageBytes
                <> BB.byteString "--"
                <> BB.byteString boundary
                <> BB.byteString "--\r\n"
      where
        field name value =
            BB.byteString "--"
                <> BB.byteString boundary
                <> BB.byteString "\r\n"
                <> BB.byteString "Content-Disposition: form-data; name=\""
                <> BB.byteString name
                <> BB.byteString "\"\r\n\r\n"
                <> BB.byteString value
                <> BB.byteString "\r\n"

        file name filename contentType contents =
            BB.byteString "--"
                <> BB.byteString boundary
                <> BB.byteString "\r\n"
                <> BB.byteString "Content-Disposition: form-data; name=\""
                <> BB.byteString name
                <> BB.byteString "\"; filename=\""
                <> BB.byteString filename
                <> BB.byteString "\"\r\n"
                <> BB.byteString "Content-Type: "
                <> BB.byteString contentType
                <> BB.byteString "\r\n\r\n"
                <> BB.byteString contents
                <> BB.byteString "\r\n"
