module Conflix.Scanner.Resources.Ffmpeg.IO (ffmpegIO) where

import Conflix.Scanner.Resources.Ffmpeg.Type
import Conflix.Scanner.Resources.Logger.Type
import Control.Exception
import qualified Data.Text as T
import FFProbe

ffmpegIO :: Logger IO -> Ffmpeg IO
ffmpegIO logger = Ffmpeg{runFfprobe = runFfprobe_ logger}

runFfprobe_ :: Logger IO -> T.Text -> IO (Maybe FFProbeData)
runFfprobe_ logger filePath =
    try @IOError (ffprobe (T.unpack filePath)) >>= \case
        Left ioErr -> Nothing <$ logIoError ioErr
        Right (Left err) -> Nothing <$ logProbeError err
        Right (Right ffData) -> return $ Just ffData
  where
    logIoError ioErr = logger.logMessage LogAttention "Failed to run ffprobe" ["error" .= show ioErr, "file" .= filePath]
    logProbeError err = logger.logMessage LogAttention "Ffprobe failed" ["error" .= show err, "file" .= filePath]
