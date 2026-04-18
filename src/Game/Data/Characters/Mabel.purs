module Game.Data.Characters.Mabel where

import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Ids (mabelDialogueId, parkId, townSquareId)
import Game.Data.Types (Dialogue, NPC)

mabelDialogue :: Dialogue
mabelDialogue =
  { id: mabelDialogueId
  , name: "Mabel"
  , greeting: "Oh good, the press. I've been waiting for someone to take this seriously. In forty-seven years I have NEVER seen this town in such a state."
  , notebookEntry: "Mabel: elderly resident, 47-year local. Has strong opinions about everything and is not shy about sharing them."
  }

mabel :: NPC
mabel =
  { dialogue: mabelDialogue
  , schedule:
      [ { timeOfDay: Day, locationId: parkId }
      , { timeOfDay: Night, locationId: townSquareId }
      ]
  }

mabelRootOptions :: GameState -> Array PlayerOption
mabelRootOptions _ =
  [ { label: "show your press credentials", action: SpeakAndAdjustTrustAction mabelDialogueId 0.2 "A REAL journalist! Finally! I've been trying to get the school newspaper to cover this but that Timmy boy keeps getting distracted by squirrels." }
  , { label: "ask about the mysterious smell", action: SetDialogueNodeAction "mabel-smell" "THE SMELL. Yes. Let me tell you about THE SMELL." }
  , { label: "ask about the garden gnomes", action: SetDialogueNodeAction "mabel-gnomes" "The gnomes! Oh, the poor gnomes. Sit down, this is going to take a while." }
  , { label: "leave conversation", action: EndDialogueAction }
  ]
