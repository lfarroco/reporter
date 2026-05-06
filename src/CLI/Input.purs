module CLI.Input where

import Effect (Effect)

foreign import promptLine :: String -> Effect String

-- | Read a single keypress without waiting for Enter (no echo).
foreign import readKey :: Effect String
