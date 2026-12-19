module Game.Data.Characters.Sal where

import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Ids (dinerId, salDialogueId)
import Game.Data.Types (Dialogue, NPC)

salDialogue :: Dialogue
salDialogue =
  { id: salDialogueId
  , name: "Sal"
  , greeting: "Welcome to Sal's! Best eggs in town since 1987. Don't mind the smell, that's character."
  , notebookEntry: "Sal: diner owner. Touchy about kitchen hygiene and quick to blame the sewer."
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
  [ { label: "show your press credentials", action: SpeakAndAdjustTrustAction salDialogueId 0.15 "A reporter! Good. Maybe you can set the record straight. My diner serves the best breakfast in the county and has nothing to do with whatever's blowing across the square." }
  , { label: "ask for local gossip", action: SetDialogueNodeAction "sal-gossip" "Pull up a stool. People talk when they're eating eggs." }
  , { label: "leave conversation", action: EndDialogueAction }
  ]
