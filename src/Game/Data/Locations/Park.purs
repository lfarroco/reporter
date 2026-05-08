module Game.Data.Locations.Park where

import Prelude

import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Characters (npcIsPresent)
import Game.Data.Characters.Groundskeeper (groundskeeper)
import Game.Data.Characters.Mabel (mabel)
import Game.Data.Ids (forestId, groundskeeperDialogueId, mabelDialogueId, parkId, townSquareId)
import Game.Map (ExitKind(..), TileMap)

parkLocation :: Location
parkLocation =
  { id: parkId
  , name: "Memorial Park"
  , connectsTo: [ townSquareId, forestId ]
  , dayDescription: "A modest park with a gazebo, two benches, and a row of pedestals where garden gnomes once stood in cheerful formation. Three pedestals are conspicuously empty. A faint but determined odor drifts in from the direction of Town Square."
  , nightDescription: "The park is still and dark. The empty gnome pedestals cast eerie little shadows under the streetlight. Somewhere nearby, a sewer vent gurgles ominously."
  }

parkMaps :: Array TileMap
parkMaps =
  [ { id: "park"
    , name: "Memorial Park"
    , rows:
        [ "╔═════════>══════════╗"
        , "║....................║"
        , "║....................║"
        , "║....................║"
      , "║.....D...D...D...?..║"
        , "║......T.....T.......║"
        , "║....................>"
        , "║....................║"
        , "║....................║"
        , "║....................║"
        , "║....................║"
        , "╚════════════════════╝"
        ]
    , exits:
        [ { x: 10, y: 0, kind: ToLocation "town-square" }
        , { x: 21, y: 6, kind: ToLocation "forest" }
        ]
    , interactions: \state ->
        [ { x: 18, y: 4, label: "Investigate area", action: InvestigateLocationAction } ]
          <> (if npcIsPresent state.timeOfDay state.location.id mabel
           then [ { x: 7, y: 5, label: "Talk to Mabel", action: StartDialogueAction mabelDialogueId } ]
           else [])
          <> (if npcIsPresent state.timeOfDay state.location.id groundskeeper
                then [ { x: 13, y: 5, label: "Talk to Bea", action: StartDialogueAction groundskeeperDialogueId } ]
                else [])
    }
  ]

parkBaseOptions :: GameState -> Array PlayerOption
parkBaseOptions _ =
  [ { label: "↩️ head back", action: MoveToAction townSquareId }
  , { label: "🌲 follow trail into Forest", action: MoveToAction forestId }
  , { label: "👥 people", action: OpenLocationPeopleAction }
  ]
