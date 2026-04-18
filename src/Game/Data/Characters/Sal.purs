module Game.Data.Characters.Sal where

import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Ids (dinerId, salDialogueId)
import Game.Data.Types (Dialogue, NPC)

salDialogue :: Dialogue
salDialogue =
  { id: salDialogueId
  , name: "Sal"
  , greeting: "Welcome to Sal's! Best eggs in town since 1987. Don't mind the smell, that's character."
  , notebookEntry: "Sal: owner of the local diner. Defensive about kitchen hygiene. Blames everything on the sewer."
  }

sal :: NPC
sal =
  { dialogue: salDialogue
  , schedule:
      [ { timeOfDay: Day, locationId: dinerId }
      ]
  }

salRootOptions :: GameState -> Array PlayerOption
salRootOptions _ =
  [ { label: "show your press credentials", action: SpeakAndAdjustTrustAction salDialogueId 0.15 "A reporter! Finally, someone to set the record straight. My diner is NOT the source of anything except excellent food and community spirit." }
  , { label: "ask about the kitchen", action: SetDialogueNodeAction "sal-kitchen" "The kitchen? My kitchen is a TEMPLE. But fine, ask your questions." }
  , { label: "ask for local gossip", action: SetDialogueNodeAction "sal-gossip" "Oh, you want gossip? Pull up a stool. I hear everything in this place." }
  , { label: "leave conversation", action: EndDialogueAction }
  ]
