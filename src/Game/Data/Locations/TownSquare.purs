module Game.Data.Locations.TownSquare where

import Prelude

import Data.Foldable (elem)
import Game.API (GameState, ItemId, Location, OptionAction(..), PlayerOption)
import Game.Data.Characters (presentNpcs)
import Game.Data.Ids (dinerId, marinaId, mayorOfficeId, parkId, playerOfficeId, townSquareId)
import Game.Data.Items (pressPassItemId)
import Game.Data.Types (NPC)

townSquareLocation :: Location
townSquareLocation =
  { id: townSquareId
  , name: "Town Square"
  , connectsTo: [ playerOfficeId, marinaId, mayorOfficeId, dinerId, parkId ]
  , dayDescription: "The square is busy enough to hide a rumor in plain sight. The public notice board faces the crossroads between the marina, town hall, and your office. A faint but unpleasant odor hangs in the air. Sal's Diner sits on the corner, and the path to Memorial Park winds off to the right."
  , nightDescription: "The square empties out after dark. The notice board creaks in the wind, and the streetlamp throws long shadows across the bench. The mysterious smell is, if anything, worse at night."
  }

hasItem :: ItemId -> GameState -> Boolean
hasItem itemId state = itemId `elem` state.inventory

npcOption :: NPC -> PlayerOption
npcOption npc =
  { label: "talk to " <> npc.dialogue.name
  , action: StartDialogueAction npc.dialogue.id
  }

townSquareBaseOptions :: GameState -> Array PlayerOption
townSquareBaseOptions state =
  [ { label: "return to Player Office", action: MoveToAction playerOfficeId }
  , { label: "walk to Marina", action: MoveToAction marinaId }
  , { label: "visit Sal's Diner", action: MoveToAction dinerId }
  , { label: "walk to Memorial Park", action: MoveToAction parkId }
  , { label: "read notice board", action: ReadNoticeBoardAction }
  ]
    <> (if hasItem pressPassItemId state then
        [ { label: "visit Mayor Office", action: MoveToAction mayorOfficeId } ]
      else
        [])
    <> map npcOption (presentNpcs state)