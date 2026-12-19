module CLI.Terminal
  ( ListCommand(..)
  , ToggleCommand(..)
  , ToggleItem
  , clampPage
  , divider
  , pageCount
  , pageItems
  , pageSize
  , parseListCommand
  , parseToggleCommand
  , renderListPromptHelp
  , renderCursorListPage
  , renderNumberedListPage
  , renderTogglePage
  , sectionTitle
  , setAllToggles
  , toggleAt
  ) where

import Prelude

import Data.Array as Array
import Data.Int as Int
import Data.Maybe (Maybe(..))
import Data.String.Common as String

pageSize :: Int
pageSize = 10

type ToggleItem =
  { label :: String
  , selected :: Boolean
  }

data ListCommand
  = ListPick Int
  | ListNextPage
  | ListPrevPage
  | ListQuit
  | ListInvalid

derive instance eqListCommand :: Eq ListCommand

data ToggleCommand
  = ToggleAt Int
  | ToggleNextPage
  | TogglePrevPage
  | ToggleAll
  | ToggleNone
  | ToggleDone
  | ToggleInvalid

derive instance eqToggleCommand :: Eq ToggleCommand

pageCount :: forall a. Array a -> Int
pageCount items =
  let
    countPages remaining pages
      | remaining <= 0 = pages
      | otherwise = countPages (remaining - pageSize) (pages + 1)
  in
    countPages (Array.length items) 0

clampPage :: Int -> Int -> Int
clampPage page totalPages
  | totalPages <= 1 = 0
  | page < 0 = 0
  | page >= totalPages = totalPages - 1
  | otherwise = page

pageItems :: forall a. Int -> Array a -> Array a
pageItems page items =
  let
    totalPages = pageCount items
    safePage = clampPage page totalPages
    offset = safePage * pageSize
  in
    Array.take pageSize (Array.drop offset items)

renderNumberedListPage :: Int -> Array String -> String
renderNumberedListPage page items =
  let
    totalPages = pageCount items
    safePage = clampPage page totalPages
    offset = safePage * pageSize
    rows =
      Array.mapWithIndex
        (\localIndex label -> show (offset + localIndex + 1) <> ". " <> label)
        (pageItems safePage items)
    body =
      if Array.null rows then
        "(no items)"
      else
        String.joinWith "\n" rows
    header =
      if totalPages <= 1 then
        ""
      else
        "Page " <> show (safePage + 1) <> "/" <> show totalPages <> "\n"
  in
    header <> body

renderListPromptHelp :: Int -> String
renderListPromptHelp totalPages =
  if totalPages <= 1 then
    "w/s or up/down: move  enter: choose  0/q: quit"
  else
    "w/s or up/down: move  enter: choose  n/p: page  0/q: quit"

renderCursorListPage :: Int -> Int -> Array String -> String
renderCursorListPage page selectedIndex items =
  let
    totalPages = pageCount items
    safePage = clampPage page totalPages
    offset = safePage * pageSize
    rows =
      Array.mapWithIndex
        (\localIndex label ->
          let
            globalIndex = offset + localIndex + 1
            marker = if globalIndex == selectedIndex then ">" else " "
          in
            marker <> " " <> show globalIndex <> ". " <> label
        )
        (pageItems safePage items)
    body =
      if Array.null rows then
        "(no items)"
      else
        String.joinWith "\n" rows
    header =
      if totalPages <= 1 then
        ""
      else
        "Page " <> show (safePage + 1) <> "/" <> show totalPages <> "\n"
  in
    header <> body

parseListCommand :: String -> ListCommand
parseListCommand rawInput =
  let
    input = String.toLower (String.trim rawInput)
  in
    if input == "0" || input == "q" || input == "quit" then
      ListQuit
    else if input == "n" || input == "next" then
      ListNextPage
    else if input == "p" || input == "prev" || input == "previous" then
      ListPrevPage
    else
      case Int.fromString input of
        Just picked | picked > 0 -> ListPick picked
        _ -> ListInvalid

renderTogglePage :: Int -> Array ToggleItem -> String
renderTogglePage page items =
  let
    pageRows = pageItems page items
    totalPages = pageCount items
    safePage = clampPage page totalPages
    offset = safePage * pageSize
    rows =
      Array.mapWithIndex
        (\localIndex item ->
          let
            marker = if item.selected then "[x]" else "[ ]"
          in
            show (offset + localIndex + 1) <> ". " <> marker <> " " <> item.label
        )
        pageRows
    body = if Array.null rows then "(no items)" else String.joinWith "\n" rows
    commands = "Commands: number toggles, all, none, done"
    paging =
      if totalPages <= 1 then
        ""
      else
        "\nPage " <> show (safePage + 1) <> "/" <> show totalPages <> " (n/p to navigate)"
  in
    body <> "\n" <> commands <> paging

parseToggleCommand :: String -> ToggleCommand
parseToggleCommand rawInput =
  let
    input = String.toLower (String.trim rawInput)
  in
    if input == "n" || input == "next" then
      ToggleNextPage
    else if input == "p" || input == "prev" || input == "previous" then
      TogglePrevPage
    else if input == "all" then
      ToggleAll
    else if input == "none" then
      ToggleNone
    else if input == "done" || input == "submit" then
      ToggleDone
    else
      case Int.fromString input of
        Just picked | picked > 0 -> ToggleAt picked
        _ -> ToggleInvalid

toggleAt :: Int -> Array ToggleItem -> Maybe (Array ToggleItem)
toggleAt oneBasedIndex items =
  if oneBasedIndex <= 0 then
    Nothing
  else
    Array.modifyAt (oneBasedIndex - 1) (\item -> item { selected = not item.selected }) items

setAllToggles :: Boolean -> Array ToggleItem -> Array ToggleItem
setAllToggles selected = map (\item -> item { selected = selected })

divider :: String
divider = "----------------------------------------"

sectionTitle :: String -> String
sectionTitle title = title <> "\n" <> divider