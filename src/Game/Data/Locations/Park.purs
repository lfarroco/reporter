module Game.Data.Locations.Park where

import Prelude

import Data.Foldable (elem)
import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Ids (parkId, townSquareId)

parkLocation :: Location
parkLocation =
  { id: parkId
  , name: "Memorial Park"
  , connectsTo: [ townSquareId ]
  , dayDescription: "A modest park with a gazebo, two benches, and a row of pedestals where garden gnomes once stood in cheerful formation. Three pedestals are conspicuously empty. A faint but determined odor drifts in from the direction of Town Square."
  , nightDescription: "The park is still and dark. The empty gnome pedestals cast eerie little shadows under the streetlight. Somewhere nearby, a sewer vent gurgles ominously."
  }

parkBaseOptions :: GameState -> Array PlayerOption
parkBaseOptions state =
  [ { label: "head back", action: MoveToAction townSquareId }
  , { label: "people", action: OpenLocationPeopleAction }
  ]
  <> (if not (elem parkId state.investigatedLocations) then
      [ { label: "investigate (1 IP)", action: InvestigateLocationAction } ]
    else
      [])
