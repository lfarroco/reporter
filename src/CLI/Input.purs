module CLI.Input where

import Effect (Effect)

foreign import promptLine :: String -> Effect String
