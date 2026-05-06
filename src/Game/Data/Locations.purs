module Game.Data.Locations where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
import Game.API (GameState, Location, LocationId, PlayerOption)
import Game.Data.Ids (dinerId, forestId, mayorOfficeId, parkId, playerOfficeId, townSquareId)
import Game.Data.Locations.Diner (dinerBaseOptions, dinerLocation, dinerMaps)
import Game.Data.Locations.Forest (forestBaseOptions, forestLocation, forestMaps)
import Game.Data.Locations.MayorOffice (mayorOfficeBaseOptions, mayorOfficeLocation, mayorOfficeMaps)
import Game.Data.Locations.Park (parkBaseOptions, parkLocation, parkMaps)
import Game.Data.Locations.PlayerOffice (playerOfficeBaseOptions, playerOfficeLocation, playerOfficeMaps)
import Game.Data.Locations.TownSquare (townSquareBaseOptions, townSquareLocation, townSquareMaps)
import Game.Map (TileMap)

allLocations :: Array Location
allLocations =
  [ playerOfficeLocation
  , townSquareLocation
  , mayorOfficeLocation
  , dinerLocation
  , parkLocation
  , forestLocation
  ]

locationOptionProviders :: Array { locationId :: LocationId, options :: GameState -> Array PlayerOption }
locationOptionProviders =
  [ { locationId: playerOfficeId, options: playerOfficeBaseOptions }
  , { locationId: townSquareId, options: townSquareBaseOptions }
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

locationMaps :: LocationId -> Array TileMap
locationMaps locId
  | locId == playerOfficeId = playerOfficeMaps
  | locId == townSquareId   = townSquareMaps
  | locId == mayorOfficeId  = mayorOfficeMaps
  | locId == dinerId        = dinerMaps
  | locId == parkId         = parkMaps
  | locId == forestId       = forestMaps
  | otherwise = []