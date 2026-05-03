module Game.Data.Characters where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
import Game.API (DialogueId, GameState, LocationId, OptionAction(..), PlayerOption, TimeOfDay)
import Game.Data.Characters.Groundskeeper (groundskeeper, groundskeeperDialogue, groundskeeperRootOptions)
import Game.Data.Characters.Mabel (mabel, mabelDialogue, mabelRootOptions)
import Game.Data.Characters.Mayor (mayor, mayorDialogue, mayorRootOptions)
import Game.Data.Characters.Sal (sal, salDialogue, salRootOptions)
import Game.Data.Characters.Timmy (timmy, timmyDialogue, timmyRootOptions)
import Game.Data.Types (Dialogue, NPC)

npcs :: Array NPC
npcs = [ mayor, sal, mabel, timmy, groundskeeper ]

dialogues :: Array Dialogue
dialogues = [ mayorDialogue, salDialogue, mabelDialogue, timmyDialogue, groundskeeperDialogue ]

rootDialogueOptions :: Array { dialogueId :: DialogueId, options :: GameState -> Array PlayerOption }
rootDialogueOptions =
  [ { dialogueId: mayorDialogue.id, options: mayorRootOptions }
  , { dialogueId: salDialogue.id, options: salRootOptions }
  , { dialogueId: mabelDialogue.id, options: mabelRootOptions }
  , { dialogueId: timmyDialogue.id, options: timmyRootOptions }
  , { dialogueId: groundskeeperDialogue.id, options: groundskeeperRootOptions }
  ]

findDialogue :: DialogueId -> Maybe Dialogue
findDialogue dialogueId = Array.find (\dialogue -> dialogue.id == dialogueId) dialogues

npcIsPresent :: TimeOfDay -> LocationId -> NPC -> Boolean
npcIsPresent timeOfDay locationId npc =
  Array.any
    (\slot -> slot.timeOfDay == timeOfDay && slot.locationId == locationId)
    npc.schedule

presentNpcs :: GameState -> Array NPC
presentNpcs state =
  Array.filter (npcIsPresent state.timeOfDay state.location.id) npcs

locationPeopleOptions :: GameState -> Array PlayerOption
locationPeopleOptions state =
  map (\npc -> { label: "talk to " <> npc.dialogue.name, action: StartDialogueAction npc.dialogue.id }) (presentNpcs state)
    <> [ { label: "back", action: CloseLocationPeopleAction } ]

baseDialogueOptions :: GameState -> DialogueId -> Array PlayerOption
baseDialogueOptions state dialogueId =
  case Array.find (\entry -> entry.dialogueId == dialogueId) rootDialogueOptions of
    Just entry -> entry.options state
    Nothing -> []

describeDialogue :: DialogueId -> String
describeDialogue dialogueId =
  case findDialogue dialogueId of
    Just dialogue -> dialogue.name
    Nothing -> "someone"

dialogueGreeting :: DialogueId -> String
dialogueGreeting dialogueId =
  case findDialogue dialogueId of
    Just dialogue -> dialogue.greeting
    Nothing -> "..."

notebookEntryForDialogue :: DialogueId -> String
notebookEntryForDialogue dialogueId =
  case findDialogue dialogueId of
    Just dialogue -> dialogue.notebookEntry
    Nothing -> "Unknown person"