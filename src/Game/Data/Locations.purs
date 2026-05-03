module Game.Data.Locations where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
import Game.API (GameState, Location, LocationId, PlayerOption)
import Game.Data.Ids (dinerId, forestId, marinaId, marinaWarehouseId, mayorOfficeId, parkId, playerOfficeId, townSquareId)
import Game.Data.Locations.Diner (dinerBaseOptions, dinerLocation)
import Game.Data.Locations.Forest (forestBaseOptions, forestLocation)
import Game.Data.Locations.Marina (marinaBaseOptions, marinaLocation)
import Game.Data.Locations.MayorOffice (mayorOfficeBaseOptions, mayorOfficeLocation)
import Game.Data.Locations.MarinaWarehouse (marinaWarehouseBaseOptions, marinaWarehouseLocation)
import Game.Data.Locations.Park (parkBaseOptions, parkLocation)
import Game.Data.Locations.PlayerOffice (playerOfficeBaseOptions, playerOfficeLocation)
import Game.Data.Locations.TownSquare (townSquareBaseOptions, townSquareLocation)

allLocations :: Array Location
allLocations =
  [ playerOfficeLocation
  , townSquareLocation
  , marinaLocation
  , marinaWarehouseLocation
  , mayorOfficeLocation
  , dinerLocation
  , parkLocation
  , forestLocation
  ]

locationOptionProviders :: Array { locationId :: LocationId, options :: GameState -> Array PlayerOption }
locationOptionProviders =
  [ { locationId: playerOfficeId, options: playerOfficeBaseOptions }
  , { locationId: townSquareId, options: townSquareBaseOptions }
  , { locationId: marinaId, options: marinaBaseOptions }
  , { locationId: marinaWarehouseId, options: marinaWarehouseBaseOptions }
  , { locationId: mayorOfficeId, options: mayorOfficeBaseOptions }
  , { locationId: dinerId, options: dinerBaseOptions }
  , { locationId: parkId, options: parkBaseOptions }
  , { locationId: forestId, options: forestBaseOptions }
  ]

findLocation :: LocationId -> Maybe Location
findLocation locationId = Array.find (\location -> location.id == locationId) allLocations

baseLocationOptions :: GameState -> Array PlayerOption
baseLocationOptions state =
  case Array.find (\entry -> entry.locationId == state.location.id) locationOptionProviders of
    Just entry -> entry.options state
    Nothing -> []