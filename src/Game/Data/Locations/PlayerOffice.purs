module Game.Data.Locations.PlayerOffice where

import Game.API (Location)
import Game.Data.Ids (playerOfficeId, townSquareId)

playerOfficeLocation :: Location
playerOfficeLocation =
  { id: playerOfficeId
  , name: "Player Office"
  , connectsTo: [ townSquareId ]
  , dayDescription: "Your office is cramped but functional. A typewriter sits on the desk, and the bed is the only way to push the investigation into the next shift."
  , nightDescription: "The office is lit by a tired desk lamp. The bed looks more tempting than the stack of notes beside the typewriter."
  }