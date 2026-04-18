module Game.Data.Locations.Diner where

import Prelude

import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Characters (presentNpcs)
import Game.Data.Ids (dinerId, townSquareId)
import Game.Data.Types (NPC)

dinerLocation :: Location
dinerLocation =
  { id: dinerId
  , name: "Sal's Diner"
  , connectsTo: [ townSquareId ]
  , dayDescription: "The diner smells like burnt coffee and decades of accumulated grease. A handwritten sign reads 'VOTED BEST EGGS 1987.' A health inspection certificate on the wall has been strategically covered by a calendar from two years ago."
  , nightDescription: "The diner is closed, but the neon 'OPEN' sign still flickers uncertainly. The smell somehow persists even through the locked door."
  }

npcOption :: NPC -> PlayerOption
npcOption npc =
  { label: "talk to " <> npc.dialogue.name
  , action: StartDialogueAction npc.dialogue.id
  }

dinerBaseOptions :: GameState -> Array PlayerOption
dinerBaseOptions state =
  [ { label: "head back to Town Square", action: MoveToAction townSquareId }
  ] <> map npcOption (presentNpcs state)
