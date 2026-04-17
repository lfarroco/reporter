module Game.Data.Locations where

import Prelude

import Data.Foldable (elem)
import Data.Maybe (Maybe(..))
import Game.API (GameState, ItemId, Location, LocationId, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Characters (presentNpcs)
import Game.Data.Facts (cratesThroughFencePhotoFactId)
import Game.Data.Ids (marinaId, marinaWarehouseId, mayorOfficeId, playerOfficeId, townSquareId)
import Game.Data.Items (cameraItemId, pressPassItemId, rustyKeyItemId)
import Game.Data.Locations.Marina (marinaLocation)
import Game.Data.Locations.MayorOffice (mayorOfficeLocation)
import Game.Data.Locations.MarinaWarehouse (marinaWarehouseLocation)
import Game.Data.Locations.PlayerOffice (playerOfficeLocation)
import Game.Data.Locations.TownSquare (townSquareLocation)
import Game.Data.Types (NPC)

findLocation :: LocationId -> Maybe Location
findLocation locationId
  | locationId == playerOfficeId = Just playerOfficeLocation
  | locationId == townSquareId = Just townSquareLocation
  | locationId == marinaId = Just marinaLocation
  | locationId == marinaWarehouseId = Just marinaWarehouseLocation
  | locationId == mayorOfficeId = Just mayorOfficeLocation
  | otherwise = Nothing

hasItem :: ItemId -> GameState -> Boolean
hasItem itemId state = itemId `elem` state.inventory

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
      , { label: "use the typewriter", action: OpenStoryBuilderAction }
      ]
  | state.location.id == townSquareId =
      [ { label: "return to Player Office", action: MoveToAction playerOfficeId }
      , { label: "walk to Marina", action: MoveToAction marinaId }
      , { label: "read notice board", action: ReadNoticeBoardAction }
      ]
        <> (if hasItem pressPassItemId state then
            [ { label: "visit Mayor Office", action: MoveToAction mayorOfficeId } ]
          else
            [])
        <> map npcOption (presentNpcs state)
  | state.location.id == marinaId =
      [ { label: "walk back to Town Square", action: MoveToAction townSquareId }
      ]
        <> map npcOption (presentNpcs state)
        <> (if hasItem rustyKeyItemId state then
            [ { label: "unlock Marina Warehouse", action: MoveToAction marinaWarehouseId } ]
          else
            [ { label: "inspect the locked warehouse gate", action: SpeakAction "The warehouse gate is locked tight. A rusty key would get you inside." } ])
        <> (if state.timeOfDay == Night && hasItem cameraItemId state then
            [ { label: "photograph the crates through the fence", action: UseCameraAction "You line up a shot through the marina fence and catch the unmarked crates in the frame." cratesThroughFencePhotoFactId } ]
          else
            [])
  | state.location.id == marinaWarehouseId =
      [ { label: "step back onto the marina docks", action: MoveToAction marinaId }
      ]
  | state.location.id == mayorOfficeId =
      [ { label: "walk back to Town Square", action: MoveToAction townSquareId }
      ] <> map npcOption (presentNpcs state)
  | otherwise = []