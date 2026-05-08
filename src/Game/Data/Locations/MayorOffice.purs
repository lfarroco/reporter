module Game.Data.Locations.MayorOffice where

import Prelude

import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Characters (npcIsPresent)
import Game.Data.Characters.Mayor (mayor)
import Game.Data.Ids (mayorDialogueId, mayorOfficeId, townSquareId)
import Game.Map (ExitKind(..), TileMap)

mayorOfficeLocation :: Location
mayorOfficeLocation =
  { id: mayorOfficeId
  , name: "Mayor Office"
  , connectsTo: [ townSquareId ]
  , dayDescription: "Town Hall is orderly and tense. Every plaque and polished surface feels designed to project control."
  , nightDescription: "Town Hall is shut for the night. The dark windows make the building feel more defensive than official."
  }

mayorOfficeMaps :: Array TileMap
mayorOfficeMaps =
  [ { id: "mayor-office"
    , name: "Mayor Office"
    , rows:
        [ "╔══════════════════╗"
        , "║..................║"
      , "║.............T....║"
        , "║..................║"
      , "║.......╤....?.....║"
        , "║..................║"
        , "║..................║"
        , "║..................║"
        , "║..................║"
        , "╚═════════>════════╝"
        ]
    , exits:
        [ { x: 10, y: 9, kind: ToLocation "town-square" }
        ]
    , interactions: \state ->
        [ { x: 12, y: 4, label: "Investigate area", action: InvestigateLocationAction } ]
          <> if npcIsPresent state.timeOfDay state.location.id mayor
               then [ { x: 14, y: 2, label: "Talk to Mayor", action: StartDialogueAction mayorDialogueId } ]
               else []
    }
  ]

mayorOfficeBaseOptions :: GameState -> Array PlayerOption
mayorOfficeBaseOptions _ =
  [ { label: "↩️ walk back to Town Square", action: MoveToAction townSquareId }
  , { label: "👥 people", action: OpenLocationPeopleAction }
  ]