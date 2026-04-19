module Game.Data.Characters where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
import Game.API (DialogueId, GameState, LocationId, OptionAction(..), PlayerOption, TimeOfDay)
import Game.Data.Characters.DockWorker (dockWorker, dockWorkerDialogue, dockWorkerRootOptions)
import Game.Data.Characters.Mabel (mabel, mabelDialogue, mabelRootOptions)
import Game.Data.Characters.Mayor (mayor, mayorDialogue, mayorRootOptions)
import Game.Data.Characters.Sal (sal, salDialogue, salRootOptions)
import Game.Data.Characters.Timmy (timmy, timmyDialogue, timmyRootOptions)
import Game.Data.Ids (dockWorkerDialogueId, mabelDialogueId, mayorDialogueId, salDialogueId, timmyDialogueId)
import Game.Data.Types (Dialogue, NPC)

npcs :: Array NPC
npcs = [ dockWorker, mayor, sal, mabel, timmy ]

findDialogue :: DialogueId -> Maybe Dialogue
findDialogue dialogueId
  | dialogueId == dockWorkerDialogueId = Just dockWorkerDialogue
  | dialogueId == mayorDialogueId = Just mayorDialogue
  | dialogueId == salDialogueId = Just salDialogue
  | dialogueId == mabelDialogueId = Just mabelDialogue
  | dialogueId == timmyDialogueId = Just timmyDialogue
  | otherwise = Nothing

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
baseDialogueOptions state dialogueId
  | dialogueId == dockWorkerDialogueId = dockWorkerRootOptions state
  | dialogueId == mayorDialogueId = mayorRootOptions state
  | dialogueId == salDialogueId = salRootOptions state
  | dialogueId == mabelDialogueId = mabelRootOptions state
  | dialogueId == timmyDialogueId = timmyRootOptions state
  | otherwise = []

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