module Game.Data.Locations.PlayerOffice where

import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Ids (playerOfficeId, townSquareId)
import Game.Map (ExitKind(..), TileMap)

playerOfficeLocation :: Location
playerOfficeLocation =
  { id: playerOfficeId
  , name: "Player Office"
  , connectsTo: [ townSquareId ]
  , dayDescription: "Your office is cramped but functional. A typewriter sits on the desk."
  , nightDescription: "The office is lit by a tired desk lamp. The bed looks more tempting than the stack of notes beside the typewriter."
  }

-- | Box-drawing wall, '.' floor, '?' investigate marker, 'D' desk, '>' exit
-- | Office is 20×9.  Door gap at column 10.  Desk at (2,2).
-- | Walking through the door leads straight to Town Square.
playerOfficeMaps :: Array TileMap
playerOfficeMaps =
  [ { id: "office"
    , name: "Player Office"
    , rows:
        [ "╔══════════════════╗"
        , "║..................║"
        , "║.╤................║"
        , "║..............?...║"
        , "║..................║"
        , "║..................║"
        , "║..................║"
        , "║..................║"
        , "╚═════════>════════╝"
        ]
    , exits:
        [ { x: 10, y: 8, kind: ToLocation "town-square" }
        ]
    , interactions: \_ ->
      [ { x: 2, y: 2, label: "Use typewriter", action: OpenStoryBuilderAction }
      , { x: 15, y: 3, label: "Investigate area", action: InvestigateLocationAction }
        ]
    }
  ]

playerOfficeBaseOptions :: GameState -> Array PlayerOption
playerOfficeBaseOptions _ =
  [ { label: "⏳ wait", action: OpenWaitMenuAction }
  , { label: "☕ make office coffee", action: CoffeeBreakAction }
  , { label: "📬 check newspaper email", action: CheckEmailAction }
  , { label: "🚶 head to Town Square", action: MoveToAction townSquareId }
  , { label: "⌨️ use the typewriter", action: OpenStoryBuilderAction }
  ]