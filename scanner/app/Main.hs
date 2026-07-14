module Main (main) where

import Control.Concurrent

main :: IO ()
main = putStrLn "Hello World" >> threadDelay 1000000000
