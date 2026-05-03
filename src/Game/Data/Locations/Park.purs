module Game.Data.Locations.Park where

import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Ids (forestId, parkId, townSquareId)

parkLocation :: Location
parkLocation =
  { id: parkId
  , name: "Memorial Park"
  , connectsTo: [ townSquareId, forestId ]
  , dayDescription: "A modest park with a gazebo, two benches, and a row of pedestals where garden gnomes once stood in cheerful formation. Three pedestals are conspicuously empty. A faint but determined odor drifts in from the direction of Town Square."
  , nightDescription: "The park is still and dark. The empty gnome pedestals cast eerie little shadows under the streetlight. Somewhere nearby, a sewer vent gurgles ominously."
  }

parkBaseOptions :: GameState -> Array PlayerOption
parkBaseOptions _ =
  [ { label: "↩️ head back", action: MoveToAction townSquareId }
  , { label: "🌲 follow trail into Forest", action: MoveToAction forestId }
  , { label: "👥 people", action: OpenLocationPeopleAction }
  ]
