module Game.Map
  ( TileMap
  , MapExit
  , MapTarget
  , TileInteraction
  , ExitKind(..)
  , Pos
  , findMap
  , isWalkable
  , exitAt
  , adjacentInteraction
  , renderMap
  , officeMap
  , streetMap
  ) where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
import Data.String as String
import Data.String.CodeUnits as CodeUnits

import Game.API.Types (OptionAction(..))

-- | A 2D position on a tile map.
type Pos = { x :: Int, y :: Int }

-- | Target for a map-to-map transition.
type MapTarget = { mapId :: String, enterX :: Int, enterY :: Int }

-- | What happens when the player steps on an exit tile.
data ExitKind
  = ToMap MapTarget
  | ToLocation String   -- LocationId string; triggers a game MoveToAction

-- | A tile that triggers a transition when the player stands on it.
type MapExit =
  { x :: Int
  , y :: Int
  , kind :: ExitKind
  }

-- | An interactive tile adjacent to which `z` fires a game action.
type TileInteraction =
  { x      :: Int
  , y      :: Int
  , label  :: String
  , action :: OptionAction
  }

-- | A tile map: a named grid of ASCII tiles, exits, and interactions.
type TileMap =
  { id           :: String
  , name         :: String
  , rows         :: Array String
  , exits        :: Array MapExit
  , interactions :: Array TileInteraction
  }

-- | '#' walls and 'D' furniture are impassable; everything else is floor.
isPassable :: Char -> Boolean
isPassable c = c /= '#' && c /= 'D'

getTileChar :: TileMap -> Pos -> Maybe Char
getTileChar tileMap { x, y } = do
  row <- Array.index tileMap.rows y
  CodeUnits.charAt x row

isWalkable :: TileMap -> Pos -> Boolean
isWalkable tileMap pos =
  case getTileChar tileMap pos of
    Just c  -> isPassable c
    Nothing -> false

exitAt :: TileMap -> Pos -> Maybe MapExit
exitAt tileMap pos =
  Array.find (\e -> e.x == pos.x && e.y == pos.y) tileMap.exits

-- | Return the first interaction adjacent (N/S/E/W) to the given position.
adjacentInteraction :: TileMap -> Pos -> Maybe TileInteraction
adjacentInteraction tileMap { x, y } =
  let
    neighbors = [ { x, y: y - 1 }, { x, y: y + 1 }, { x: x - 1, y }, { x: x + 1, y } ]
    at pos = Array.find (\i -> i.x == pos.x && i.y == pos.y) tileMap.interactions
  in
    Array.findMap at neighbors

-- ---------------------------------------------------------------------------
-- Emoji rendering
-- ---------------------------------------------------------------------------

-- | Map an internal tile character to its 2-column-wide emoji glyph.
tileGlyph :: Char -> String
tileGlyph '#' = "🧱"
tileGlyph 'D' = "🗄️"
tileGlyph '>' = "🚪"
tileGlyph _   = "  "   -- floor = two spaces

playerGlyph :: String
playerGlyph = "🧑"

-- | Render the map with emoji tiles, placing the player glyph at their pos.
renderMap :: TileMap -> Pos -> String
renderMap tileMap { x: px, y: py } =
  String.joinWith "\n" (Array.mapWithIndex renderRow tileMap.rows)
  where
  renderRow rowIdx rowStr =
    String.joinWith ""
      ( Array.mapWithIndex
          (\colIdx c ->
            if colIdx == px && rowIdx == py then playerGlyph
            else tileGlyph c
          )
          (CodeUnits.toCharArray rowStr)
      )

-- ---------------------------------------------------------------------------
-- Map definitions
-- '#' = wall  '.' = floor  'D' = desk (impassable)  '>' = exit
-- ---------------------------------------------------------------------------

-- | The player's office interior (26×9).
-- | Door gap at (12, 8) leads to the street.
-- | Desk tiles at (4,2) and (5,2); interact with z to use the typewriter.
officeMap :: TileMap
officeMap =
  { id: "office"
  , name: "Player Office"
  , rows:
      [ "##########################"
      , "#........................#"
      , "#...DD...................#"
      , "#........................#"
      , "#........................#"
      , "#........................#"
      , "#........................#"
      , "#........................#"
      , "############.#############"
      ]
  , exits:
      [ { x: 12, y: 8, kind: ToMap { mapId: "street", enterX: 12, enterY: 1 } }
      ]
  , interactions:
      [ { x: 4, y: 2, label: "Use typewriter", action: OpenStoryBuilderAction }
      , { x: 5, y: 2, label: "Use typewriter", action: OpenStoryBuilderAction }
      ]
  }

-- | The street outside the office (26×12).
-- | Exit at (12, 0) goes back inside.
-- | Exit at (24, 10) triggers the Town Square game transition.
streetMap :: TileMap
streetMap =
  { id: "street"
  , name: "Street"
  , rows:
      [ "############.#############"
      , "#........................#"
      , "#........................#"
      , "#........................#"
      , "#........................#"
      , "#........................#"
      , "#........................#"
      , "#........................#"
      , "#........................#"
      , "#........................#"
      , "#......................>.#"
      , "##########################"
      ]
  , exits:
      [ { x: 12, y:  0, kind: ToMap { mapId: "office", enterX: 12, enterY: 7 } }
      , { x: 23, y: 10, kind: ToLocation "town-square" }
      ]
  , interactions: []
  }

allMaps :: Array TileMap
allMaps = [ officeMap, streetMap ]

findMap :: String -> Maybe TileMap
findMap mapId = Array.find (\m -> m.id == mapId) allMaps
