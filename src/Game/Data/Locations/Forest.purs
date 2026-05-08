module Game.Data.Locations.Forest where

import Prelude

import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Characters (npcIsPresent)
import Game.Data.Characters.Groundskeeper (groundskeeper)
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
      , "║....╔═╗........?....║"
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
    , interactions: \state ->
        [ { x: 16, y: 3, label: "Investigate area", action: InvestigateLocationAction } ]
          <> if npcIsPresent state.timeOfDay state.location.id groundskeeper
               then [ { x: 15, y: 7, label: "Talk to Bea", action: StartDialogueAction groundskeeperDialogueId } ]
               else []
    }
  ]

forestBaseOptions :: GameState -> Array PlayerOption
forestBaseOptions _ =
  [ { label: "↩️ return to Memorial Park", action: MoveToAction parkId }
  , { label: "👥 people", action: OpenLocationPeopleAction }
  ]