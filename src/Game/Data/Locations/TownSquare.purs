module Game.Data.Locations.TownSquare where

import Game.API (Location)
import Game.Data.Ids (marinaId, mayorOfficeId, playerOfficeId, townSquareId)

townSquareLocation :: Location
townSquareLocation =
  { id: townSquareId
  , name: "Town Square"
  , connectsTo: [ playerOfficeId, marinaId, mayorOfficeId ]
  , dayDescription: "The square is busy enough to hide a rumor in plain sight. The public notice board faces the crossroads between the marina, town hall, and your office."
  , nightDescription: "The square empties out after dark. The notice board creaks in the wind, and the streetlamp throws long shadows across the bench."
  }