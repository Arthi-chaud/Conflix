module Conflix.Scanner.Resources.Ffmpeg.IO (ffmpegIO) where

import Conflix.Scanner.Resources.Ffmpeg.Type
import Conflix.Scanner.Resources.Logger.Type
import Control.Exception
import Data.ByteString
import qualified Data.Text as T
import FFProbe
import System.Process
import Text.Printf

ffmpegIO :: Logger IO -> Ffmpeg IO
ffmpegIO logger = Ffmpeg{runFfprobe = runFfprobe_ logger, extractThumbnail = extractThumbnail_ logger}

runFfprobe_ :: Logger IO -> T.Text -> IO (Maybe FFProbeData)
runFfprobe_ logger filePath =
    try @IOError (ffprobe (T.unpack filePath)) >>= \case
        Left ioErr -> Nothing <$ logIoError ioErr
        Right (Left err) -> Nothing <$ logProbeError err
        Right (Right ffData) -> return $ Just ffData
  where
    logIoError ioErr = logger.logMessage LogAttention "Failed to run ffprobe" ["error" .= show ioErr, "file" .= filePath]
    logProbeError err = logger.logMessage LogAttention "Ffprobe failed" ["error" .= show err, "file" .= filePath]

extractThumbnail_ :: Logger IO -> T.Text -> (Int, Int) -> IO (Maybe ByteString)
extractThumbnail_ logger filePath (start, end) =
    catch @IOError
        ( do
            (_, Just stdout, _, _) <- createProcess (proc "ffmpeg" ffmpegArgs){std_out = CreatePipe, std_err = CreatePipe} -- TODO: for stderr, use handle to /dev/null
            bs <- hGetContents stdout
            return $ Just bs
        )
        (\e -> Nothing <$ logger.logMessage LogAttention "Failed to run extract thumbnail" ["error" .= show e])
  where
    timestamp = floor ((fromIntegral end + fromIntegral start) / (2 :: Double)) :: Int
    ffmpegArgs =
        [ "-ss" -- Position of the thumbnail
        , printf "%.2d:%.2d:%.2d" (timestamp `div` 3600) ((timestamp `div` 60) `mod` 60) (timestamp `mod` 60)
        , "-i"
        , T.unpack filePath
        , "-vf" -- Set aspect ratio, avoiding distortion
        , "scale='max(iw,iw*sar)':'max(ih,ih/sar)',select='gte(n,1)'"
        , "-frames:v"
        , "1"
        , "-f"
        , "image2"
        , "-c:v"
        , "mjpeg" -- output codec
        , "pipe:1"
        ]
