module Conflix.Common.Image (readEnvImgDir, checkImgDir) where

import Control.Monad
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
