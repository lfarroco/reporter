module Main where

import Prelude

import CLI.Input (promptLine)
import CLI.Terminal
  ( ListCommand(..)
  , clampPage
  , pageCount
  , parseListCommand
  , renderListPromptHelp
  , renderNumberedListPage
  )
import Data.Array as Array
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Console (log)
import Game.API (GameState, TimeOfDay(..), currentOptions, describeLocation, selectOption)
import Game.Data (gameData, initialState)

pad2 :: Int -> String
pad2 value =
  if value < 10 then
    "0" <> show value
  else
    show value

clockLabel :: GameState -> String
clockLabel state = pad2 state.currentHour <> ":" <> pad2 state.currentMinute

activeLeadLabel :: GameState -> String
activeLeadLabel state =
  case state.activeDailyLead of
    Just _ -> "set"
    Nothing -> "none"

timeOfDayLabel :: GameState -> String
timeOfDayLabel state =
  case state.timeOfDay of
    Day -> "Day"
    Night -> "Night"

printState :: GameState -> Int -> Effect Unit
printState state page = do
  let optionLabels = map _.label (currentOptions gameData state)
  let totalPages = pageCount optionLabels
  let safePage = clampPage page totalPages
  log
    ( "Status: " <> clockLabel state
        <> " | time " <> timeOfDayLabel state
        <> " | location " <> state.location.name
        <> " | credibility " <> show state.credibility
        <> " | insight " <> show state.insight
        <> " | inbox " <> show (Array.length state.emailInbox)
        <> " | active lead " <> activeLeadLabel state
    )
  log (describeLocation gameData state)
  log ("Available options:\n" <> renderNumberedListPage safePage optionLabels)
  log (renderListPromptHelp totalPages)

runChoice :: Int -> GameState -> Effect Unit
runChoice picked state = do
  let result = selectOption gameData picked state
  log "\n========================================"
  log result.reply
  runLoop result.state 0

handleInput :: String -> GameState -> Int -> Effect Unit
handleInput rawInput state page =
  let
    optionLabels = map _.label (currentOptions gameData state)
    optionCount = Array.length optionLabels
    totalPages = pageCount optionLabels
    safePage = clampPage page totalPages
  in
    case parseListCommand rawInput of
      ListQuit ->
        log "Goodbye!"

      ListNextPage ->
        runLoop state (clampPage (safePage + 1) totalPages)

      ListPrevPage ->
        runLoop state (clampPage (safePage - 1) totalPages)

      ListPick picked ->
        if picked < 1 || picked > optionCount then do
          log ("Invalid option. Available options:\n" <> renderNumberedListPage safePage optionLabels)
          log (renderListPromptHelp totalPages)
          runLoop state safePage
        else
          runChoice picked state

      ListInvalid -> do
        log "Please enter a valid option number."
        log (renderListPromptHelp totalPages)
        runLoop state safePage

runLoop :: GameState -> Int -> Effect Unit
runLoop state page = do
  printState state page
  choice <- promptLine "> "
  handleInput choice state page

main :: Effect Unit
main = do
  log "Game API CLI"
  let optionCount = show (Array.length (currentOptions gameData initialState))
  log ("Pick an option number and press Enter (0-" <> optionCount <> ").")
  log "Use n/p to navigate pages when the options list has more than 10 entries."
  runLoop initialState 0
