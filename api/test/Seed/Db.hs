module Seed.Db (Seed, S, runS, seedDb, wipeDb) where

import qualified Conflix.Api.Db.Models as Db
import Control.Monad.Reader
import Hasql.Pool
import Hasql.Statement
import Hasql.Transaction
import Hasql.Transaction.Sessions
import Rel8

type Seed a = Pool -> IO a

type S a = Hasql.Statement.Statement () a

runS :: Pool -> S a -> IO a
runS pool stmt = do
    res <- liftIO $ use pool $ transaction Serializable Write $ statement () stmt
    case res of
        Right val -> pure val
        Left err -> fail (show err)

seedDb :: Pool -> Seed a -> IO a
seedDb pool runSeed = runSeed pool

wipeDb :: Pool -> IO ()
wipeDb pool = runS pool $ run_ $ do
    delete_ Db.imageSchema
    delete_ Db.artistSchema
    delete_ Db.chapterSchema
    delete_ Db.extraSchema
    delete_ Db.movieSchema
    delete_ Db.fileSchema
    delete_ Db.packageSchema
  where
    delete_ schema =
        Rel8.delete $
            Delete
                { from = schema
                , using = pure ()
                , deleteWhere = \_ _ -> true
                , returning = NoReturning
                }
