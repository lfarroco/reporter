module Game.Data.Characters.Groundskeeper where

import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Ids (groundskeeperDialogueId, parkId, townSquareId)
import Game.Data.Types (Dialogue, NPC)

groundskeeperDialogue :: Dialogue
groundskeeperDialogue =
  { id: groundskeeperDialogueId
  , name: "Bea"
  , greeting: "If this is about the flower beds, yes, I know about the soil fungus. If it's about the missing gnomes, get in line."
  , notebookEntry: "Bea: park groundskeeper. Takes care of Memorial Park and is fed up with people blaming her for the missing gnomes."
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
  [ { label: "show your press credentials", action: SpeakAndAdjustTrustAction groundskeeperDialogueId 0.15 "Good. Maybe someone will finally print that I'm the one keeping this park together." }
  , { label: "ask about park maintenance", action: SpeakAction "Twelve rose bushes need pruning, the sprinkler timer broke Monday, and now everybody wants to ask me about lawn ornaments." }
  , { label: "leave conversation", action: EndDialogueAction }
  ]
