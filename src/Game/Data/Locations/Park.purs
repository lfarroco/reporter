module Game.Data.Locations.Park where

import Prelude

import Data.Array as Array
import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Characters (presentNpcs)
import Game.Data.Ids (forestId, parkId, townSquareId)

parkLocation :: Location
parkLocation =
  { id: parkId
  , name: "Memorial Park"
  , connectsTo: [ townSquareId, forestId ]
  , dayDescription: "A quiet park with a gazebo, a couple of benches, and a row of stone pedestals along the path. Three of the pedestals are empty."
  , nightDescription: "The park is dark and quiet. The empty pedestals sit under the streetlight, and a sewer vent near the gazebo hums softly."
  }

parkBaseOptions :: GameState -> Array PlayerOption
parkBaseOptions state =
  [ { label: "↩️ head back to Town Square", action: MoveToAction townSquareId }
  , { label: "🌲 follow trail into Forest", action: MoveToAction forestId }
  ]
    <> if Array.null (presentNpcs state) then
        []
       else
        [ { label: "👥 people", action: OpenLocationPeopleAction } ]
