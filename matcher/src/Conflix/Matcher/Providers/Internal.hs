module Conflix.Matcher.Providers.Internal (
    readProviderToggleEnvVar,
    logProviderEnabled,
) where

import Conflix.Common.Logger
import Data.Functor ((<&>))
import qualified Data.Text as T
import System.Environment.Blank

-- | Reads env var, says whether provider should be enabled or not
--
-- By default, provider is enabled. If value equals "0" or is empty, provider is disabled
{-# INLINE readProviderToggleEnvVar #-}
readProviderToggleEnvVar ::
    -- | env var prefix (e.g. "DISCOGS")
    String ->
    IO Bool
readProviderToggleEnvVar envVarPrefix =
    getEnvDefault (envVarPrefix <> "_ENABLE") "1" <&> (\s -> not (s == "0" || null s))

{-# INLINE logProviderEnabled #-}
logProviderEnabled :: T.Text -> Bool -> Logger -> IO ()
logProviderEnabled providerName isEnabled logger =
    logger LogInfo (providerName <> " provider " <> isEnabledStr) []
  where
    isEnabledStr = if isEnabled then "enabled" else "disabled"
