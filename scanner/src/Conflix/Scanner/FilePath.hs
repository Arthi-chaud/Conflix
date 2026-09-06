module Conflix.Scanner.FilePath (
    FilePath,

    -- * Convert

    --- * OsPath
    fromOsPath,
    toOsPath,
    withOsPath,
    --- * Text
    fromText,
    toText,
    --- * Log failures
    logTextToFilePathFailure,
    logFilePathToTextFailure,

    -- * Utils
    makeRelative,
) where

import Conflix.Scanner.Resources.Logger.Type
import Control.Exception (Exception (displayException))
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import qualified System.OsPath as OsPath
import qualified System.OsPath.Internal as OsPath
import Prelude hiding (FilePath)

newtype FilePath = FilePath {toOsPath :: OsPath.OsPath}

toText :: FilePath -> Either String T.Text
toText (FilePath fp) = either (Left . displayException) (Right . T.pack) $ OsPath.decodeUtf fp

fromText :: T.Text -> Either String FilePath
fromText txt =
    either (Left . displayException) (Right . FilePath) $
        OsPath.fromBytes (T.encodeUtf8 txt)

fromOsPath :: OsPath.OsPath -> FilePath
fromOsPath = FilePath

{-# INLINE withOsPath #-}
withOsPath :: (OsPath.OsPath -> OsPath.OsPath) -> FilePath -> FilePath
withOsPath f = FilePath . f . toOsPath

{-# INLINE makeRelative #-}
makeRelative :: FilePath -> FilePath -> FilePath
makeRelative (FilePath a) (FilePath b) = FilePath $ OsPath.makeRelative a b

logTextToFilePathFailure :: Logger m -> T.Text -> String -> m ()
logTextToFilePathFailure logger textFilePath msg =
    logger.logMessage
        LogAttention
        "Couldn't convert text to filepath"
        ["file path" .= textFilePath, "error" .= msg]

logFilePathToTextFailure :: Logger m -> FilePath -> String -> m ()
logFilePathToTextFailure logger (FilePath osStr) msg =
    logger.logMessage
        LogAttention
        "Couldn't convert filepath to text"
        ["file path" .= show osStr, "error" .= msg]
