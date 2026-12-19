module CLI.Input where

import Effect (Effect)

foreign import promptLine :: String -> Effect String

foreign import readKey :: Effect String

foreign import randomSeed :: Effect Int
