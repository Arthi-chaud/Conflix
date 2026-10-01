module Conflix.Api.Client.Requests.Image (
    submitImage,
    Dto (..),
    SourceFile (..),
    ImageType (..),
    ImageUploadTarget (..),
) where

import Conflix.Api.Client.Requests.Internal
import Conflix.Api.Client.Type
import Control.Monad
import qualified Data.Aeson as Aeson
import qualified Data.ByteString as BS
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import qualified Data.UUID as UUID
import qualified Network.HTTP.Client as Http
import qualified Network.HTTP.Client.MultipartFormData as Http

data Dto = Dto
    { targetType :: ImageUploadTarget
    , targetId :: UUID.UUID
    , imageType :: ImageType
    , sourceFile :: SourceFile
    }

data SourceFile = FilePath T.Text | Bytes BS.ByteString

data ImageType = Banner | Poster | Thumbnail | ArtistAvatar | Logo | Backdrop

data ImageUploadTarget = Artist | Package | Movie | Extra | Chapter

submitImage :: Dto -> Api ()
submitImage Dto{..} = toApi $ \apiUrl logger -> do
    initReq <- Http.parseRequest (apiUrl <> "/images")
    req <- Http.formDataBody formData initReq{Http.method = "POST"}
    void $ jsonRequest @Aeson.Object logger req (const $ pure (Just ()))
  where
    formData = fileField : textFields
    fileField = case sourceFile of
        FilePath fp -> Http.partFile "image" (T.unpack fp)
        Bytes bs ->
            Http.partFileRequestBody "image" "dummy.jpeg" $
                Http.RequestBodyBS bs
    textFields =
        foldr
            (\(fieldName, fieldValue) -> (Http.partBS fieldName (T.encodeUtf8 fieldValue) :))
            []
            ( [
                  ( "resource_type"
                  , case targetType of
                        Artist -> "artist"
                        Package -> "package"
                        Movie -> "movie"
                        Extra -> "extra"
                        Chapter -> "chapter"
                  )
              , ("resource_id", UUID.toText targetId)
              ,
                  ( "image_type"
                  , case imageType of
                        Banner -> "banner"
                        Poster -> "poster"
                        Thumbnail -> "thumbnail"
                        ArtistAvatar -> "avatar"
                        Logo -> "logo"
                        Backdrop -> "backdrop"
                  )
              ]
                ++ case sourceFile of
                    FilePath fp -> [("image_path", fp)]
                    Bytes _ -> []
            )
