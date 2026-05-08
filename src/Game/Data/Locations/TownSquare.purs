module Game.Data.Locations.TownSquare where

import Prelude

import Data.Foldable (elem)
import Game.API (GameState, ItemId, Location, OptionAction(..), PlayerOption)
import Game.Data.Characters (npcIsPresent)
import Game.Data.Characters.Timmy (timmy)
import Game.Data.Ids (dinerId, mayorOfficeId, parkId, playerOfficeId, townSquareId, timmyDialogueId)
import Game.Data.Items (pressPassItemId)
import Game.Map (ExitKind(..), TileMap)

townSquareLocation :: Location
townSquareLocation =
  { id: townSquareId
  , name: "Town Square"
  , connectsTo: [ playerOfficeId, mayorOfficeId, dinerId, parkId ]
  , dayDescription: "The square is busy enough to hide a rumor in plain sight. The public notice board faces the crossroads between town hall and your office. Sal's Diner sits on the corner, and the path to Memorial Park winds off to the right."
  , nightDescription: "The square empties out after dark. The notice board creaks in the wind, and the streetlamp throws long shadows across the bench."
  }

-- | Town Square map (26×14).
-- | Exits: top (x=10) mayor office, left (x=0,y=1) player office,
-- |        bottom-left (x=8,y=12) park, bottom-right (x=21,y=12) diner.
-- | N = notice board (impassable, z to read)
-- | T = Timmy (impassable, z to talk)
-- | ? = investigate marker (impassable, z to investigate)
townSquareMaps :: Array TileMap
townSquareMaps =
  [ { id: "town-square"
    , name: "Town Square"
    , rows:
        [ "╔═════════>══════════════╗"
        , ">........................║"
        , "║........................║"
        , "║....N...........?.......║"
        , "║........................║"
        , "║..T............┌─────┐..║"
        , "║...............│Sal's│..║"
        , "║...............├─────┤..║"
        , "║...............└──#──┘..║"
        , "║....┌────┐..............║"
        , "║....│park│..............║"
        , "║....└────┘..............║"
        , "║═══════>════════════════║"
        , "╚════════════════════════╝"
        ]
    , exits:
        [ { x: 10, y:  0, kind: ToLocation "mayor-office"  }
        , { x:  0, y:  1, kind: ToLocation "player-office" }
        , { x:  8, y: 12, kind: ToLocation "park"          }
        , { x: 21, y: 12, kind: ToLocation "diner"         }
        ]
    , interactions: \state ->
        [ { x: 5, y: 3, label: "Read notice board", action: ReadNoticeBoardAction }
        , { x: 16, y: 3, label: "Investigate area", action: InvestigateLocationAction }
        ]
          <> if npcIsPresent state.timeOfDay state.location.id timmy
               then [ { x: 3, y: 5, label: "Talk to Timmy", action: StartDialogueAction timmyDialogueId } ]
               else []
    }
  ]

hasItem :: ItemId -> GameState -> Boolean
hasItem itemId state = itemId `elem` state.inventory

townSquareBaseOptions :: GameState -> Array PlayerOption
townSquareBaseOptions state =
  [ { label: "🏢 return to Player Office", action: MoveToAction playerOfficeId }
  , { label: "🍽️ visit Sal's Diner", action: MoveToAction dinerId }
  , { label: "🌳 walk to Memorial Park", action: MoveToAction parkId }
  , { label: "📰 read notice board", action: ReadNoticeBoardAction }
  , { label: "👥 people", action: OpenLocationPeopleAction }
  ]
    <> (if hasItem pressPassItemId state then
        [ { label: "🏛️ visit Mayor Office", action: MoveToAction mayorOfficeId } ]
      else
        [])