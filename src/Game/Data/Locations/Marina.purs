module Game.Data.Locations.Marina where

import Game.API (Location)
import Game.Data.Ids (marinaId, townSquareId)

marinaLocation :: Location
marinaLocation =
  { id: marinaId
  , name: "Marina"
  , connectsTo: [ townSquareId ]
  , dayDescription: "The marina smells like salt and diesel. Workers can move crates in the open here without drawing much attention."
  , nightDescription: "The marina is mostly quiet at night. Beyond the fence, stacked crates and weak security lighting make the place feel worth a second look."
  }