module Conflix.Scanner.Path.MetadataParser.CatchGroup (CatchGroup (..), pCatchGroup) where

import Data.Char
import qualified Data.Text as T
import Data.Void (Void)
import Text.Megaparsec
import Text.Megaparsec.Char

data CatchGroup
    = PackageYear
    | PackageArtist
    | PackageName
    | MovieArtist
    | MovieName
    | MovieYear
    | ExtraArtist
    | ExtraName
    | ExtraType
    | ExtraIndex
    deriving (Eq, Show)

pCatchGroup :: Parsec Void T.Text CatchGroup
pCatchGroup = foldr (\(s, group) rest -> (group <$ string' s) <|> rest) fail_ catchGroups
  where
    catchGroups =
        [ ("PackageYear", PackageYear)
        , ("PackageName", PackageName)
        , ("PackageArtist", PackageArtist)
        , ("MovieName", MovieName)
        , ("MovieYear", MovieYear)
        , ("MovieArtist", MovieArtist)
        , ("ExtraArtist", ExtraArtist)
        , ("ExtraType", ExtraType)
        , ("ExtraName", ExtraName)
        , ("ExtraIndex", ExtraIndex)
        ]
    fail_ = do
        unknownGroup <- takeWhile1P Nothing isAlpha
        fail $ "Unknown metadata group: " ++ T.unpack unknownGroup
