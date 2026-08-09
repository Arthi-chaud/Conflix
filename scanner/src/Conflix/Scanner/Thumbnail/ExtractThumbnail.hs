module Conflix.Scanner.Thumbnail.ExtractThumbnail (extractThumbnail) where

import Conflix.Scanner.Job (Job (Job))

extractThumbnail :: Job IO
extractThumbnail = Job "Extract Thumbnail" $ const $ pure ()
