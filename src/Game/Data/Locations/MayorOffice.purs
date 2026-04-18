module Game.Data.Locations.MayorOffice where

import Prelude

import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Characters (presentNpcs)
import Game.Data.Ids (mayorOfficeId, townSquareId)
import Game.Data.Types (NPC)

mayorOfficeLocation :: Location
mayorOfficeLocation =
  { id: mayorOfficeId
  , name: "Mayor Office"
  , connectsTo: [ townSquareId ]
  , dayDescription: "Town Hall is orderly and tense. Every plaque and polished surface feels designed to project control."
  , nightDescription: "Town Hall is shut for the night. The dark windows make the building feel more defensive than official."
  }

npcOption :: NPC -> PlayerOption
npcOption npc =
  { label: "talk to " <> npc.dialogue.name
  , action: StartDialogueAction npc.dialogue.id
  }

mayorOfficeBaseOptions :: GameState -> Array PlayerOption
mayorOfficeBaseOptions state =
  [ { label: "walk back to Town Square", action: MoveToAction townSquareId }
  ] <> map npcOption (presentNpcs state)