module Game.Data.Locations where

import Prelude

import Data.Maybe (Maybe(..))
import Game.API (GameState, Location, LocationId, OptionAction(..), PlayerOption)
import Game.Data.Characters (presentNpcs)
import Game.Data.Ids (marinaId, mayorOfficeId, playerOfficeId, townSquareId)
import Game.Data.Locations.Marina (marinaLocation)
import Game.Data.Locations.MayorOffice (mayorOfficeLocation)
import Game.Data.Locations.PlayerOffice (playerOfficeLocation)
import Game.Data.Locations.TownSquare (townSquareLocation)
import Game.Data.Types (NPC)

findLocation :: LocationId -> Maybe Location
findLocation locationId
  | locationId == playerOfficeId = Just playerOfficeLocation
  | locationId == townSquareId = Just townSquareLocation
  | locationId == marinaId = Just marinaLocation
  | locationId == mayorOfficeId = Just mayorOfficeLocation
  | otherwise = Nothing

npcOption :: NPC -> PlayerOption
npcOption npc =
  { label: "talk to " <> npc.dialogue.name
  , action: StartDialogueAction npc.dialogue.id
  }

locationOptions :: GameState -> Array PlayerOption
locationOptions state
  | state.location.id == playerOfficeId =
      [ { label: "review the bed and sleep until the next shift", action: SleepAction }
      , { label: "head to Town Square", action: MoveToAction townSquareId }
      ]
  | state.location.id == townSquareId =
      [ { label: "return to Player Office", action: MoveToAction playerOfficeId }
      , { label: "walk to Marina", action: MoveToAction marinaId }
      , { label: "visit Mayor Office", action: MoveToAction mayorOfficeId }
      ] <> map npcOption (presentNpcs state)
  | state.location.id == marinaId =
      [ { label: "walk back to Town Square", action: MoveToAction townSquareId }
      ] <> map npcOption (presentNpcs state)
  | state.location.id == mayorOfficeId =
      [ { label: "walk back to Town Square", action: MoveToAction townSquareId }
      ] <> map npcOption (presentNpcs state)
  | otherwise = []