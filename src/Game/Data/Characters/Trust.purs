module Game.Data.Characters.Trust where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
import Game.API (DialogueId, GameState)

currentTrust :: GameState -> DialogueId -> Number
currentTrust state dialogueId =
  case Array.find (\entry -> entry.dialogueId == dialogueId) state.npcTrust of
    Just entry -> entry.trust
    Nothing -> 0.5