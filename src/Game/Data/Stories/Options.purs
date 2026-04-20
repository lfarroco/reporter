module Game.Data.Stories.Options where

import Prelude

import Game.API (OptionAction(..), PlayerOption)

option :: String -> OptionAction -> PlayerOption
option label action = { label, action }

repeatableIpQuestion :: String -> Int -> String -> PlayerOption
repeatableIpQuestion baseLabel cost line =
  option (baseLabel <> " (✨" <> show cost <> " IP)") (SpendIPAndSpeakAction cost line)

optionsWhen :: Boolean -> Array PlayerOption -> Array PlayerOption
optionsWhen condition options =
  if condition then options else []

eitherOption :: Boolean -> PlayerOption -> PlayerOption -> PlayerOption
eitherOption condition onTrue onFalse =
  if condition then onTrue else onFalse

backAndLeave :: String -> Array PlayerOption
backAndLeave backLine =
  [ option "back to broader questions" (ClearDialogueNodeAction backLine)
  , option "leave conversation" EndDialogueAction
  ]
