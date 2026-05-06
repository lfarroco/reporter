module Game.Data.Locations.Forest where

import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Ids (forestId, groundskeeperDialogueId, parkId)
import Game.Map (ExitKind(..), TileMap)

forestLocation :: Location
forestLocation =
  { id: forestId
  , name: "Forest"
  , connectsTo: [ parkId ]
  , dayDescription: "Tall pines crowd out the town noise. A narrow footpath leads into a clearing where the undergrowth looks recently disturbed."
  , nightDescription: "The forest path is dark and close, with branches clicking overhead. Something about the clearing ahead feels deliberate."
  }

forestMaps :: Array TileMap
forestMaps =
  [ { id: "forest"
    , name: "Forest"
    , rows:
        [ "╔════════════════════╗"
        , "║....................║"
        , "║....................║"
        , "║....╔═╗.............║"
        , "║....................║"
        , "║.............╔═╗....║"
        , ">....................║"
        , "║..............T.....║"
        , "║....╔═╗.............║"
        , "║....................║"
        , "║....................║"
        , "╚════════════════════╝"
        ]
    , exits:
        [ { x: 0, y: 6, kind: ToLocation "park" }
        ]
    , interactions:
        [ { x: 15, y: 7, label: "Talk to Groundskeeper", action: StartDialogueAction groundskeeperDialogueId }
        ]
    }
  ]

forestBaseOptions :: GameState -> Array PlayerOption
forestBaseOptions _ =
  [ { label: "↩️ return to Memorial Park", action: MoveToAction parkId }
  , { label: "👥 people", action: OpenLocationPeopleAction }
  ]