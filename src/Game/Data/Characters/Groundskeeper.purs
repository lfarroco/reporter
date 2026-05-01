module Game.Data.Characters.Groundskeeper where

import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Ids (groundskeeperDialogueId, parkId, townSquareId)
import Game.Data.Types (Dialogue, NPC)

groundskeeperDialogue :: Dialogue
groundskeeperDialogue =
  { id: groundskeeperDialogueId
  , name: "Bea"
  , greeting: "If this is about the flower beds, yes, I know about the soil fungus. If it's about the missing gnomes, get in line."
  , notebookEntry: "Bea: park groundskeeper. Protective of Memorial Park and tired of being blamed for the gnome mess."
  }

groundskeeper :: NPC
groundskeeper =
  { dialogue: groundskeeperDialogue
  , schedule:
      [ { timeOfDay: Day, locationId: parkId }
      , { timeOfDay: Night, locationId: townSquareId }
      ]
  }

groundskeeperRootOptions :: GameState -> Array PlayerOption
groundskeeperRootOptions _ =
  [ { label: "show your press credentials", action: SpeakAndAdjustTrustAction groundskeeperDialogueId 0.15 "Good. Maybe someone will finally print that I maintain this park, I don't loot it." }
  , { label: "ask about park maintenance", action: SpeakAction "I've got twelve rose bushes, one broken sprinkler timer, and now a missing-gnome panic. Busy week." }
  , { label: "leave conversation", action: EndDialogueAction }
  ]
