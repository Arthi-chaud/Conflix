module Conflix.Scanner.Resources.Ffmpeg.Type (Ffmpeg (..), ffmpegNoop) where

import Data.ByteString
import qualified Data.Text as T
import FFProbe

data Ffmpeg m = Ffmpeg
    { runFfprobe :: T.Text -> m (Maybe FFProbeData)
    , extractThumbnail :: T.Text -> (Int, Int) -> m (Maybe ByteString)
    }

ffmpegNoop :: (Applicative m) => Ffmpeg m
ffmpegNoop = Ffmpeg (const $ pure Nothing) (\_ _ -> pure Nothing)
