module CLI.Screen where

import Prelude

import Effect (Effect)

foreign import renderScreen :: String -> Effect Unit