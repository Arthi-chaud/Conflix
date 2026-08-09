module Conflix.Scanner.Thumbnail.ExtractChaptersThumbnails (extractChaptersThumbnails) where

import Conflix.Scanner.Job (Job (Job))

extractChaptersThumbnails :: Job IO
extractChaptersThumbnails = Job "Extract Chapters Thumbnails" $ const $ pure ()
