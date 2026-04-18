module Game.Data.Locations where

import Prelude

import Data.Maybe (Maybe(..))
import Game.API (GameState, Location, LocationId, PlayerOption)
import Game.Data.Ids (dinerId, marinaId, marinaWarehouseId, mayorOfficeId, parkId, playerOfficeId, townSquareId)
import Game.Data.Locations.Diner (dinerBaseOptions, dinerLocation)
import Game.Data.Locations.Marina (marinaBaseOptions, marinaLocation)
import Game.Data.Locations.MayorOffice (mayorOfficeBaseOptions, mayorOfficeLocation)
import Game.Data.Locations.MarinaWarehouse (marinaWarehouseBaseOptions, marinaWarehouseLocation)
import Game.Data.Locations.Park (parkBaseOptions, parkLocation)
import Game.Data.Locations.PlayerOffice (playerOfficeBaseOptions, playerOfficeLocation)
import Game.Data.Locations.TownSquare (townSquareBaseOptions, townSquareLocation)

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

baseLocationOptions :: GameState -> Array PlayerOption
baseLocationOptions state
  | state.location.id == playerOfficeId = playerOfficeBaseOptions state
  | state.location.id == townSquareId = townSquareBaseOptions state
  | state.location.id == marinaId = marinaBaseOptions state
  | state.location.id == marinaWarehouseId = marinaWarehouseBaseOptions state
  | state.location.id == mayorOfficeId = mayorOfficeBaseOptions state
  | state.location.id == dinerId = dinerBaseOptions state
  | state.location.id == parkId = parkBaseOptions state
  | otherwise = []