module Game.Map
  ( TileMap
  , MapExit
  , MapTarget
  , TileInteraction
  , ExitKind(..)
  , Pos
  , isWalkable
  , exitAt
  , adjacentInteraction
  , renderMap
  ) where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
import Data.String as String
import Data.String.CodeUnits as CodeUnits

import Game.API.Types (GameState, OptionAction)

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
-- | interactions is a function of GameState so NPC tiles can reflect schedules.
type TileMap =
  { id           :: String
  , name         :: String
  , rows         :: Array String
  , exits        :: Array MapExit
  , interactions :: GameState -> Array TileInteraction
  }

ansiReset :: String
ansiReset = "\x1b[0m"

ansiWrap :: String -> String -> String
ansiWrap code text = "\x1b[" <> code <> "m" <> text <> ansiReset

isWallGlyph :: Char -> Boolean
isWallGlyph c =
  c == '#'
    || c == '│'
    || c == '─'
    || c == '┌'
    || c == '┐'
    || c == '└'
    || c == '┘'
    || c == '├'
    || c == '┤'
    || c == '║'
    || c == '═'
    || c == '╔'
    || c == '╗'
    || c == '╚'
    || c == '╝'
    || c == '╠'
    || c == '╣'
    || c == '╦'
    || c == '╩'
    || c == '╬'

colorizeTile :: Char -> String
colorizeTile c
  | c == '@' = ansiWrap "1;93" "@"
  | c == '>' = ansiWrap "1;96" ">"
  | c == 'N' = ansiWrap "1;33" "N"
  | c == 'T' = ansiWrap "1;95" "T"
  | c == '?' = ansiWrap "1;91" "?"
  | c == 'D' || c == '╤' = ansiWrap "33" (CodeUnits.singleton c)
  | c == '.' = ansiWrap "32" "."
  | isWallGlyph c = ansiWrap "90" (CodeUnits.singleton c)
  | otherwise = CodeUnits.singleton c

-- | '#' walls, box-drawing wall glyphs, furniture, notice board, NPC, and '?' markers are impassable.
isPassable :: Char -> Boolean
isPassable c =
  c /= '#'
    && c /= '│'
    && c /= '─'
    && c /= '┌'
    && c /= '┐'
    && c /= '└'
    && c /= '┘'
    && c /= '├'
    && c /= '┤'
    && c /= '║'
    && c /= '═'
    && c /= '╔'
    && c /= '╗'
    && c /= '╚'
    && c /= '╝'
    && c /= '╠'
    && c /= '╣'
    && c /= '╦'
    && c /= '╩'
    && c /= '╬'
    && c /= 'D'
    && c /= '╤'
    && c /= 'N'
    && c /= 'T'
    && c /= '?'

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
adjacentInteraction :: TileMap -> GameState -> Pos -> Maybe TileInteraction
adjacentInteraction tileMap state { x, y } =
  let
    neighbors = [ { x, y: y - 1 }, { x, y: y + 1 }, { x: x - 1, y }, { x: x + 1, y } ]
    at pos = Array.find (\i -> i.x == pos.x && i.y == pos.y) (tileMap.interactions state)
  in
    Array.findMap at neighbors

-- | Render the tile map, placing '@' at the player's position.
renderMap :: TileMap -> Pos -> String
renderMap tileMap { x: px, y: py } =
  String.joinWith "\n" (Array.mapWithIndex renderRow tileMap.rows)
  where
  renderRow rowIdx rowStr =
    String.joinWith ""
      ( Array.mapWithIndex
          (\colIdx c ->
            if colIdx == px && rowIdx == py then colorizeTile '@'
            else colorizeTile c
          )
          (CodeUnits.toCharArray rowStr)
      )
