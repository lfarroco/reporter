module Game.Data.Locations.TownSquare where

import Prelude

import Data.Foldable (elem)
import Game.API (GameState, ItemId, Location, OptionAction(..), PlayerOption)
import Game.Data.Ids (dinerId, mayorOfficeId, parkId, playerOfficeId, townSquareId)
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
-- | '>' at (1,7)  = back to Player Office
-- | 'N' is the notice board (impassable, interact with z)
townSquareMaps :: Array TileMap
townSquareMaps =
  [ { id: "town-square"
    , name: "Town Square"
    , rows:
        [ "##########################"
        , "#........................#"
        , "#........................#"
        , "#........................#"
        , "#........................#"
        , "#....N...................#"
        , "#........................#"
        , ">........................#"
        , "#........................#"
        , "#........................#"
        , "#........................#"
        , "#........................#"
        , "#........................#"
        , "##########################"
        ]
    , exits:
        [ { x: 0, y: 7, kind: ToLocation "player-office" }
        ]
    , interactions:
        [ { x: 5, y: 5, label: "Read notice board", action: ReadNoticeBoardAction }
        ]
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