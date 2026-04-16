module Game.Data where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
import Game.API
  ( DialogueId(..)
  , GameData
  , GameState
  , Location
  , LocationId(..)
  , OptionAction(..)
  , PlayerOption
  , TimeOfDay(..)
  , createInitialState
  )

type Dialogue =
  { id :: DialogueId
  , name :: String
  , greeting :: String
  , notebookEntry :: String
  }

type NPC =
  { dialogue :: Dialogue
  , schedule :: Array ScheduleSlot
  }

type ScheduleSlot =
  { timeOfDay :: TimeOfDay
  , locationId :: LocationId
  }

playerOfficeId :: LocationId
playerOfficeId = LocationId "player-office"

townSquareId :: LocationId
townSquareId = LocationId "town-square"

marinaId :: LocationId
marinaId = LocationId "marina"

mayorOfficeId :: LocationId
mayorOfficeId = LocationId "mayor-office"

dockWorkerDialogueId :: DialogueId
dockWorkerDialogueId = DialogueId "dock-worker"

mayorDialogueId :: DialogueId
mayorDialogueId = DialogueId "mayor"

playerOfficeLocation :: Location
playerOfficeLocation =
  { id: playerOfficeId
  , name: "Player Office"
  , connectsTo: [ townSquareId ]
  , dayDescription: "Your office is cramped but functional. A typewriter sits on the desk, and the bed is the only way to push the investigation into the next shift."
  , nightDescription: "The office is lit by a tired desk lamp. The bed looks more tempting than the stack of notes beside the typewriter."
  }

townSquareLocation :: Location
townSquareLocation =
  { id: townSquareId
  , name: "Town Square"
  , connectsTo: [ playerOfficeId, marinaId, mayorOfficeId ]
  , dayDescription: "The square is busy enough to hide a rumor in plain sight. The public notice board faces the crossroads between the marina, town hall, and your office."
  , nightDescription: "The square empties out after dark. The notice board creaks in the wind, and the streetlamp throws long shadows across the bench."
  }

marinaLocation :: Location
marinaLocation =
  { id: marinaId
  , name: "Marina"
  , connectsTo: [ townSquareId ]
  , dayDescription: "The marina smells like salt and diesel. Workers can move crates in the open here without drawing much attention."
  , nightDescription: "The marina is mostly quiet at night. Beyond the fence, stacked crates and weak security lighting make the place feel worth a second look."
  }

mayorOfficeLocation :: Location
mayorOfficeLocation =
  { id: mayorOfficeId
  , name: "Mayor Office"
  , connectsTo: [ townSquareId ]
  , dayDescription: "Town Hall is orderly and tense. Every plaque and polished surface feels designed to project control."
  , nightDescription: "Town Hall is shut for the night. The dark windows make the building feel more defensive than official."
  }

findLocation :: LocationId -> Maybe Location
findLocation locationId
  | locationId == playerOfficeId = Just playerOfficeLocation
  | locationId == townSquareId = Just townSquareLocation
  | locationId == marinaId = Just marinaLocation
  | locationId == mayorOfficeId = Just mayorOfficeLocation
  | otherwise = Nothing

dockWorkerDialogue :: Dialogue
dockWorkerDialogue =
  { id: dockWorkerDialogueId
  , name: "dock worker"
  , greeting: "You looking into the marina noise too? I heard the crates shift long after sunset."
  , notebookEntry: "Dock Worker: works the marina by day and keeps an eye on late-night crate movement."
  }

mayorDialogue :: Dialogue
mayorDialogue =
  { id: mayorDialogueId
  , name: "mayor"
  , greeting: "If this is about the marina, I expect you to report carefully."
  , notebookEntry: "Mayor: defensive about marina questions and eager to control the official version of events."
  }

dockWorker :: NPC
dockWorker =
  { dialogue: dockWorkerDialogue
  , schedule:
      [ { timeOfDay: Day, locationId: marinaId }
      , { timeOfDay: Night, locationId: townSquareId }
      ]
  }

mayor :: NPC
mayor =
  { dialogue: mayorDialogue
  , schedule:
      [ { timeOfDay: Day, locationId: mayorOfficeId }
      ]
  }

npcs :: Array NPC
npcs = [ dockWorker, mayor ]

findDialogue :: DialogueId -> Maybe Dialogue
findDialogue dialogueId
  | dialogueId == dockWorkerDialogueId = Just dockWorkerDialogue
  | dialogueId == mayorDialogueId = Just mayorDialogue
  | otherwise = Nothing

npcIsPresent :: TimeOfDay -> LocationId -> NPC -> Boolean
npcIsPresent timeOfDay locationId npc =
  Array.any
    (\slot -> slot.timeOfDay == timeOfDay && slot.locationId == locationId)
    npc.schedule

presentNpcs :: GameState -> Array NPC
presentNpcs state =
  Array.filter (npcIsPresent state.timeOfDay state.location.id) npcs

npcOption :: NPC -> PlayerOption
npcOption npc =
  { label: "talk to " <> npc.dialogue.name
  , action: StartDialogueAction npc.dialogue.id
  }

locationOptions :: GameState -> Array PlayerOption
locationOptions state
  | state.location.id == playerOfficeId =
    [ { label: "review the bed and sleep until the next shift", action: SleepAction }
    , { label: "head to Town Square", action: MoveToAction townSquareId }
    ]
  | state.location.id == townSquareId =
      [ { label: "return to Player Office", action: MoveToAction playerOfficeId }
      , { label: "walk to Marina", action: MoveToAction marinaId }
      , { label: "visit Mayor Office", action: MoveToAction mayorOfficeId }
      ] <> map npcOption (presentNpcs state)
  | state.location.id == marinaId =
      [ { label: "walk back to Town Square", action: MoveToAction townSquareId }
      ] <> map npcOption (presentNpcs state)
  | state.location.id == mayorOfficeId =
      [ { label: "walk back to Town Square", action: MoveToAction townSquareId }
      ] <> map npcOption (presentNpcs state)
  | otherwise = []

dialogueOptions :: GameState -> DialogueId -> Array PlayerOption
dialogueOptions state dialogueId
  | dialogueId == dockWorkerDialogueId =
      let
        trust = currentTrust state dockWorkerDialogueId

        trustGate =
          if trust >= 0.7 then
            [ { label: "ask who signed for the crates", action: SpeakAction "No manifest listed a sender, but I saw the mayor's car outside the gate before dawn." } ]
          else
            []
      in
        [ { label: "show your press credentials", action: SpeakAndAdjustTrustAction dockWorkerDialogueId 0.2 "All right, maybe you're serious about this. I'll tell you what I heard if you don't burn me in print." }
        , { label: "ask about last night", action: SpeakAction "After dark I heard chains drag and a truck leave with its lights off. That's not normal unloading." }
        , { label: "ask about the crates", action: SpeakAction "The crates showed up with no shipping marks. Everyone was told not to ask who signed for them." }
        , { label: "ask about the mayor", action: SpeakAction "The mayor started visiting the gate more often this week. He never used to care about dock work." }
        ] <> trustGate <> [ { label: "leave conversation", action: EndDialogueAction } ]
  | dialogueId == mayorDialogueId =
      [ { label: "ask about the marina", action: SpeakAction "Routine inspections keep this town solvent. That is the only story there." }
      , { label: "ask about the noise complaint", action: SpeakAction "A loose winch, nothing more. I would hate to see gossip dressed up as reporting." }
      , { label: "ask about public records", action: SpeakAction "My office keeps orderly books. If you need a statement, ask through the proper channel." }
      , { label: "leave conversation", action: EndDialogueAction }
      ]
  | otherwise = []

currentTrust :: GameState -> DialogueId -> Number
currentTrust state dialogueId =
  case Array.find (\entry -> entry.dialogueId == dialogueId) state.npcTrust of
    Just entry -> entry.trust
    Nothing -> 0.5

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

gameData :: GameData
gameData =
  { findLocation
  , locationOptions
  , dialogueOptions
  , describeDialogue
  , dialogueGreeting
  , notebookEntryForDialogue
  }

initialState :: GameState
initialState = createInitialState gameData playerOfficeId
