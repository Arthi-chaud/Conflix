{-# LANGUAGE TypeApplications #-}

module Conflix.Common.Image (
    readEnvImgDir,
    checkImgDir,
    createImageDir,
    deleteImageDir,
    imagePath,
    ImageQuality (..),
) where

import Conflix.Common.Env
import Control.Exception.Base (SomeException, try)
import Control.Monad
import Data.List (isSuffixOf)
import Data.UUID
import GHC.Generics
import System.Directory

readEnvImgDir :: IO FilePath
readEnvImgDir = getEnvNotNull "IMG_DIR"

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

data ImageQuality = Original deriving stock (Eq, Show, Ord, Enum, Bounded, Generic)

imageDir :: FilePath -> UUID -> FilePath
imageDir fp uuid = (if "/" `isSuffixOf` fp then fp else fp <> "/") <> toString uuid

createImageDir :: FilePath -> UUID -> IO ()
createImageDir fp uuid = createDirectoryIfMissing True $ imageDir fp uuid

deleteImageDir :: FilePath -> UUID -> IO ()
deleteImageDir fp uuid =
    void $
        try @SomeException $
            removeDirectoryRecursive $
                imageDir fp uuid

imagePath :: FilePath -> UUID -> ImageQuality -> FilePath
imagePath fp uuid q = imageDir fp uuid <> "/" <> fileName <> ".webp"
  where
    fileName = case q of
        Original -> "original"
