module Conflix.Common.Image (readEnvImgDir, checkImgDir, imagePath, ImageQuality (..)) where

import Control.Monad
import Data.UUID
import System.Directory
import System.Environment (getEnv)

readEnvImgDir :: IO FilePath
readEnvImgDir = getEnv "IMG_DIR"

checkImgDir ::
    -- | The path to the image directory
    FilePath ->
    -- | Set to true if we expect the directory to be writeable
    Bool ->
    IO ()
checkImgDir dir canWrite = do
    exists <- doesDirectoryExist dir
    if not exists
        then createDirectoryIfMissing True dir
        else do
            p <- getPermissions dir
            when (canWrite && not (writable p)) $ fail "IMG_DIR is not writeable"
            unless (readable p) $ fail "IMG_DIR is not readable"

data ImageQuality = Original deriving (Eq, Show)

imagePath :: FilePath -> UUID -> ImageQuality -> FilePath
imagePath fp uuid q = fp <> "/" <> toString uuid <> fileName <> ".jpg"
  where
    fileName = case q of
        Original -> "original"
