module Conflix.Scanner.Resources.Logger.Type (Logger (..), loggerNoop) where

data Logger (m :: * -> *) = Logger

loggerNoop :: Logger m
loggerNoop = Logger
