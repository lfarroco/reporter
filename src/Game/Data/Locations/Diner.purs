module Game.Data.Locations.Diner where

import Prelude

import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Characters (npcIsPresent)
import Game.Data.Characters.Sal (sal)
import Game.Data.Ids (dinerId, salDialogueId, townSquareId)
import Game.Map (ExitKind(..), TileMap)

dinerLocation :: Location
dinerLocation =
  { id: dinerId
  , name: "Sal's Diner"
  , connectsTo: [ townSquareId ]
  , dayDescription: "The diner smells like burnt coffee and decades of accumulated grease. A handwritten sign reads 'VOTED BEST EGGS 1987.' A health inspection certificate on the wall has been strategically covered by a calendar from two years ago."
  , nightDescription: "The diner is closed, but the neon 'OPEN' sign still flickers uncertainly. The smell somehow persists even through the locked door."
  }

dinerMaps :: Array TileMap
dinerMaps =
  [ { id: "diner"
    , name: "Sal's Diner"
    , rows:
        [ "╔═════════>════════╗"
        , "║..................║"
        , "║.............T....║"
        , "║..DDDDDD..........║"
        , "║..................║"
      , "║..........DDDDD.?.║"
        , "║..................║"
        , "║..................║"
        , "║..................║"
        , "╚══════════════════╝"
        ]
    , exits:
        [ { x: 10, y: 0, kind: ToLocation "town-square" }
        ]
    , interactions: \state ->
        [ { x: 16, y: 5, label: "Investigate area", action: InvestigateLocationAction } ]
          <> if npcIsPresent state.timeOfDay state.location.id sal
               then [ { x: 14, y: 2, label: "Talk to Sal", action: StartDialogueAction salDialogueId } ]
               else []
    }
  ]

dinerBaseOptions :: GameState -> Array PlayerOption
dinerBaseOptions _ =
  [ { label: "↩️ head back to Town Square", action: MoveToAction townSquareId }
  , { label: "⏳ wait 30 minutes", action: WaitAction 30 }
  , { label: "☕ order diner coffee", action: CoffeeBreakAction }
  , { label: "👥 people", action: OpenLocationPeopleAction }
  ]
