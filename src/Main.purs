module Main where

import Prelude

import CLI.Input (promptLine)
import CLI.Screen (renderScreen)
import CLI.Terminal
  ( ListCommand(..)
  , clampPage
  , pageCount
  , parseListCommand
  , renderListPromptHelp
  , renderNumberedListPage
  )
import Data.Array as Array
import Data.Int as Int
import Data.Maybe (Maybe(..))
import Data.String as String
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

formatOneDecimal :: Number -> String
formatOneDecimal value =
  show (Int.toNumber (Int.round (value * 10.0)) / 10.0)

frameForState :: GameState -> Int -> Maybe String -> String
frameForState state page lastMessage =
  let
      optionLabels = map _.label (currentOptions gameData state)
      totalPages = pageCount optionLabels
      safePage = clampPage page totalPages
      status =
        "Status: " <> clockLabel state
          <> " | time " <> timeOfDayLabel state
          <> " | location " <> state.location.name
          <> " | credibility " <> formatOneDecimal state.credibility
          <> " | insight " <> show state.insight
          <> " | inbox " <> show (Array.length state.emailInbox)
          <> " | active lead " <> activeLeadLabel state
      messageSection =
        case lastMessage of
          Just message -> "Last event:\n" <> message <> "\n\n"
          Nothing -> ""
      helpText = renderListPromptHelp totalPages
  in
    String.joinWith "\n"
      [ "Local Reporter CLI (live screen mode)"
      , "========================================"
      , status
      , ""
      , describeLocation gameData state
      , ""
      , "Available options:"
      , renderNumberedListPage safePage optionLabels
      , ""
      , helpText
      , ""
      , messageSection
      ]

runChoice :: Int -> GameState -> Effect Unit
runChoice picked state = do
  let result = selectOption gameData picked state
  runLoop result.state 0 (Just result.reply)

handleInput :: String -> GameState -> Int -> Maybe String -> Effect Unit
handleInput rawInput state page _ =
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
        runLoop state (clampPage (safePage + 1) totalPages) Nothing

      ListPrevPage ->
        runLoop state (clampPage (safePage - 1) totalPages) Nothing

      ListPick picked ->
        if picked < 1 || picked > optionCount then do
          runLoop state safePage (Just "Invalid option number for the current menu.")
        else
          runChoice picked state

      ListInvalid ->
        runLoop state safePage (Just "Please enter a valid command.")

runLoop :: GameState -> Int -> Maybe String -> Effect Unit
runLoop state page lastMessage = do
  renderScreen (frameForState state page lastMessage)
  choice <- promptLine "> "
  handleInput choice state page lastMessage

main :: Effect Unit
main = do
  runLoop initialState 0 Nothing
