module Game.Data.Locations.Forest where

import Prelude

import Data.Array as Array
import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Characters (presentNpcs)
import Game.Data.Ids (forestId, parkId)

forestLocation :: Location
forestLocation =
  { id: forestId
  , name: "Forest"
  , connectsTo: [ parkId ]
  , dayDescription: "Tall pines crowd out the town noise. A narrow footpath leads into a clearing where the undergrowth looks recently disturbed."
  , nightDescription: "The forest path is dark and close, with branches clicking overhead. Something about the clearing ahead feels deliberate."
  }

forestBaseOptions :: GameState -> Array PlayerOption
forestBaseOptions state =
  [ { label: "↩️ return to Memorial Park", action: MoveToAction parkId }
  ]
    <> if Array.null (presentNpcs state) then
        []
       else
        [ { label: "👥 people", action: OpenLocationPeopleAction } ]
