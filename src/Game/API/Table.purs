module Game.API.Table where

import Prelude

import Data.Array as Array
import Data.Foldable (foldl, intercalate)
import Data.String as String

type Column a =
  { header :: String
  , render :: a -> String
  }

padRight :: Int -> String -> String
padRight n s =
  let padding = n - String.length s
  in if padding <= 0 then s else s <> String.fromCodePointArray (Array.replicate padding (String.codePointFromChar ' '))

-- Computes max column widths from headers and actual row data, then renders
-- a markdown-style table with a header, separator, and one row per item.
renderTable :: forall a. Array (Column a) -> Array a -> String
renderTable columns rows =
  let
    colWidths =
      map
        (\col ->
          foldl
            (\acc row -> max acc (String.length (col.render row)))
            (String.length col.header)
            rows
        )
        columns

    cell :: Int -> String -> String
    cell width value = " " <> padRight width value <> " "

    headerLine =
      "|" <> intercalate "|" (Array.zipWith (\col w -> cell w col.header) columns colWidths) <> "|"

    sepLine =
      "|"
        <> intercalate "|"
            (map (\w -> " " <> String.fromCodePointArray (Array.replicate w (String.codePointFromChar '-')) <> " ") colWidths)
        <> "|"

    renderRow row =
      "|" <> intercalate "|" (Array.zipWith (\col w -> cell w (col.render row)) columns colWidths) <> "|"
  in
    intercalate "\n" ([ headerLine, sepLine ] <> map renderRow rows)
