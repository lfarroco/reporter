module Game.Data.Locations where

import Prelude

import Data.Foldable (elem)
import Data.Maybe (Maybe(..))
import Game.API (GameState, ItemId, Location, LocationId, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Characters (presentNpcs)
import Game.Data.Facts (cratesThroughFencePhotoFactId, wheelbarrowTracksFactId, sewerVentOpenFactId, gnomePhotoFactId)
import Game.Data.Ids (dinerId, marinaId, marinaWarehouseId, mayorOfficeId, parkId, playerOfficeId, townSquareId)
import Game.Data.Items (cameraItemId, pressPassItemId, rustyKeyItemId)
import Game.Data.Locations.Diner (dinerLocation)
import Game.Data.Locations.Marina (marinaLocation)
import Game.Data.Locations.MayorOffice (mayorOfficeLocation)
import Game.Data.Locations.MarinaWarehouse (marinaWarehouseLocation)
import Game.Data.Locations.Park (parkLocation)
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
  | locationId == dinerId = Just dinerLocation
  | locationId == parkId = Just parkLocation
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
      , { label: "visit Sal's Diner", action: MoveToAction dinerId }
      , { label: "walk to Memorial Park", action: MoveToAction parkId }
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
  | state.location.id == dinerId =
      [ { label: "head back to Town Square", action: MoveToAction townSquareId }
      ] <> map npcOption (presentNpcs state)
  | state.location.id == parkId =
      [ { label: "head back to Town Square", action: MoveToAction townSquareId }
      ]
        <> map npcOption (presentNpcs state)
        <> [ { label: "examine the empty gnome pedestals", action: SpeakAction "Three stone pedestals sit in a row. Each has a clean outline where a gnome once stood, surrounded by a thin ring of undisturbed moss. Whoever took them was surprisingly careful — or had a lot of practice." }
           , { label: "look at the wheelbarrow tracks", action: SpeakAndDiscoverFactAction "Fresh tracks cut through the grass, leading from the empty pedestals toward the marina road. The ruts are deep — whatever was in that wheelbarrow was heavier than it looked." wheelbarrowTracksFactId }
           , { label: "inspect the old sewer vent", action: SpeakAndDiscoverFactAction "An old iron sewer vent near the gazebo has its cover propped open with a stick. The smell is noticeably worse here. Someone — or something — opened this recently." sewerVentOpenFactId }
           ]
        <> (if hasItem cameraItemId state then
            [ { label: "photograph the empty gnome pedestals", action: UseCameraAction "You snap a photo of the empty pedestals. The scrape marks and a single tiny gnome hat left behind tell a sad, absurd story." gnomePhotoFactId } ]
          else
            [])
  | otherwise = []