module Game.API.Table where

import Prelude

import Data.Array as Array
import Data.Foldable (foldl, intercalate)
import Data.Maybe (Maybe(..))
import Data.String as String
import Data.String.CodeUnits as CU
import Data.String.Pattern (Pattern(..))

type Column a =
  { header :: String
  , render :: a -> String
  , maxWidth :: Maybe Int
  }

padRight :: Int -> String -> String
padRight n s =
  let padding = n - String.length s
  in if padding <= 0 then s else s <> String.fromCodePointArray (Array.replicate padding (String.codePointFromChar ' '))

maxLineLength :: String -> Int
maxLineLength s =
  foldl
    (\acc line -> max acc (CU.length line))
    0
    (String.split (Pattern "\n") s)

hardWrapWord :: Int -> String -> Array String
hardWrapWord width word
  | width <= 0 = [ word ]
  | CU.length word <= width = [ word ]
  | otherwise = [ CU.take width word ] <> hardWrapWord width (CU.drop width word)

wrapLine :: Int -> String -> Array String
wrapLine width line
  | width <= 0 = [ line ]
  | line == "" = [ "" ]
  | otherwise =
      let
        wordsToWrap = Array.filter (_ /= "") (String.split (Pattern " ") line)
        tokens = Array.concatMap (hardWrapWord width) wordsToWrap
        folded =
          foldl
            (\acc token ->
              if acc.current == "" then
                acc { current = token }
              else if CU.length acc.current + 1 + CU.length token <= width then
                acc { current = acc.current <> " " <> token }
              else
                { lines: acc.lines <> [ acc.current ], current: token }
            )
            { lines: [], current: "" }
            tokens
      in
        if folded.current == "" then
          if Array.null folded.lines then [ "" ] else folded.lines
        else
          folded.lines <> [ folded.current ]

wrapCell :: Int -> String -> Array String
wrapCell width value =
  Array.concatMap (wrapLine width) (String.split (Pattern "\n") value)

-- Computes max column widths from headers and actual row data, then renders
-- a markdown-style table with a header, separator, and one row per item.
renderTable :: forall a. Array (Column a) -> Array a -> String
renderTable columns rows =
  let
    naturalColWidths =
      map
        (\col ->
          foldl
            (\acc row -> max acc (maxLineLength (col.render row)))
            (maxLineLength col.header)
            rows
        )
        columns

    colWidths =
      Array.zipWith
        (\col natural ->
          case col.maxWidth of
            Just w -> max 1 (min natural (max 1 w))
            Nothing -> max 1 natural
        )
        columns
        naturalColWidths

    cell :: Int -> String -> String
    cell width value = " " <> padRight width value <> " "

    renderLogicalRow :: Array (Array String) -> Array String
    renderLogicalRow rowCells =
      let
        lineCount = foldl (\acc lines -> max acc (Array.length lines)) 1 rowCells
      in
        map
          (\lineIndex ->
            "|"
              <> intercalate "|"
                  (Array.zipWith
                    (\lines w ->
                      case Array.index lines lineIndex of
                        Just value -> cell w value
                        Nothing -> cell w ""
                    )
                    rowCells
                    colWidths
                  )
              <> "|"
          )
                (Array.range 0 (lineCount - 1))

    headerLines = renderLogicalRow (Array.zipWith (\col w -> wrapCell w col.header) columns colWidths)

    sepLine =
      "|"
        <> intercalate "|"
            (map (\w -> " " <> String.fromCodePointArray (Array.replicate w (String.codePointFromChar '-')) <> " ") colWidths)
        <> "|"

    renderRow row =
      renderLogicalRow (Array.zipWith (\col w -> wrapCell w (col.render row)) columns colWidths)
  in
    intercalate "\n" (headerLines <> [ sepLine ] <> Array.concatMap renderRow rows)
