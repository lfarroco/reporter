module Game.Data.Locations.Marina where

import Prelude

import Data.Foldable (elem)
import Game.API (GameState, ItemId, Location, OptionAction(..), PlayerOption)
import Game.Data.Characters (presentNpcs)
import Game.Data.Items (rustyKeyItemId)
import Game.Data.Ids (marinaId, marinaWarehouseId, townSquareId)
import Game.Data.Types (NPC)

marinaLocation :: Location
marinaLocation =
  { id: marinaId
  , name: "Marina"
  , connectsTo: [ townSquareId, marinaWarehouseId ]
  , dayDescription: "The marina smells like salt and diesel. Workers can move crates in the open here without drawing much attention."
  , nightDescription: "The marina is mostly quiet at night. Beyond the fence, stacked crates and weak security lighting make the place feel worth a second look."
  }

hasItem :: ItemId -> GameState -> Boolean
hasItem itemId state = itemId `elem` state.inventory

npcOption :: NPC -> PlayerOption
npcOption npc =
  { label: "talk to " <> npc.dialogue.name
  , action: StartDialogueAction npc.dialogue.id
  }

marinaBaseOptions :: GameState -> Array PlayerOption
marinaBaseOptions state =
  [ { label: "walk back to Town Square", action: MoveToAction townSquareId }
  ]
    <> map npcOption (presentNpcs state)
    <> (if hasItem rustyKeyItemId state then
        [ { label: "unlock Marina Warehouse", action: MoveToAction marinaWarehouseId } ]
      else
        [ { label: "inspect the locked warehouse gate", action: SpeakAction "The warehouse gate is locked tight. A rusty key would get you inside." } ])