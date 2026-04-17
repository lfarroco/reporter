module Game.Data.Locations.MayorOffice where

import Game.API (Location)
import Game.Data.Ids (mayorOfficeId, townSquareId)

mayorOfficeLocation :: Location
mayorOfficeLocation =
  { id: mayorOfficeId
  , name: "Mayor Office"
  , connectsTo: [ townSquareId ]
  , dayDescription: "Town Hall is orderly and tense. Every plaque and polished surface feels designed to project control."
  , nightDescription: "Town Hall is shut for the night. The dark windows make the building feel more defensive than official."
  }