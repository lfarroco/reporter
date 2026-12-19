module Game.Data.Characters.Mabel where

import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Ids (mabelDialogueId, parkId, townSquareId)
import Game.Data.Types (Dialogue, NPC)

mabelDialogue :: Dialogue
mabelDialogue =
  { id: mabelDialogueId
  , name: "Mabel"
  , greeting: "Oh good, the press. I've been waiting for someone to take this seriously. In forty-seven years I have never seen this town in such a state."
  , notebookEntry: "Mabel: 47-year local who keeps tabs on everything in town and writes letters to the council about most of it."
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
  [ { label: "show your press credentials", action: SpeakAndAdjustTrustAction mabelDialogueId 0.2 "A real journalist! Finally. I tried getting the school paper to cover this, but that Timmy boy kept getting distracted by squirrels." }
  , { label: "leave conversation", action: EndDialogueAction }
  ]
