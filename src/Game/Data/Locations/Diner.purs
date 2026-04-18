module Game.Data.Locations.Diner where

import Game.API (Location)
import Game.Data.Ids (dinerId, townSquareId)

dinerLocation :: Location
dinerLocation =
  { id: dinerId
  , name: "Sal's Diner"
  , connectsTo: [ townSquareId ]
  , dayDescription: "The diner smells like burnt coffee and decades of accumulated grease. A handwritten sign reads 'VOTED BEST EGGS 1987.' A health inspection certificate on the wall has been strategically covered by a calendar from two years ago."
  , nightDescription: "The diner is closed, but the neon 'OPEN' sign still flickers uncertainly. The smell somehow persists even through the locked door."
  }
