module Endpoints.ArtistSpec (spec) where

import qualified Conflix.Api.Endpoints as Conflix
import qualified Network.Wai.Handler.Warp as Warp
import Test.Hspec

withApp :: (Warp.Port -> IO ()) -> IO ()
withApp = Warp.testWithApplication $ do
    let logger = pure ()
        st = MkState{..}
    hoistServer (Proxy :: Proxy Conflix.Endpoints) (`runReaderT` st) server

-- testWithApplication makes sure the action is executed after the server has
-- started and is being properly shutdown.
-- Warp.testWithApplication (pure userApp) action

spec :: Spec
spec = pure ()
