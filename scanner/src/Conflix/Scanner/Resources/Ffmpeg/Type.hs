module Conflix.Scanner.Resources.Ffmpeg.Type (Ffmpeg (..), ffmpegNoop) where

import qualified Data.Text as T
import FFProbe

newtype Ffmpeg m = Ffmpeg
    { runFfprobe :: T.Text -> m (Maybe FFProbeData)
    }

ffmpegNoop :: (Applicative m) => Ffmpeg m
ffmpegNoop = Ffmpeg (const $ pure Nothing)
