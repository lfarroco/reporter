module Main where

import Prelude

import CLI.Input (promptLine)
import Data.Array as Array
import Data.Int as Int
import Data.Maybe (Maybe(..))
import Data.String.Common as String
import Effect (Effect)
import Effect.Console (log)
import Game.API (GameState, TimeOfDay(..), currentOptions, describeLocation, optionsText, selectOption)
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

printState :: GameState -> Effect Unit
printState state = do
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
  log ("Available options:\n" <> optionsText gameData state)
  log "0. quit"

runChoice :: Int -> GameState -> Effect Unit
runChoice picked state = do
  let result = selectOption gameData picked state
  log "\n========================================"
  log result.reply
  runLoop result.state

handleInput :: String -> GameState -> Effect Unit
handleInput rawInput state =
  let
    input = String.trim rawInput
  in
    if input == "0" then
      log "Goodbye!"
    else
      case Int.fromString input of
        Nothing -> do
          log "Please enter a valid option number."
          runLoop state

        Just picked ->
          let
            optionCount = Array.length (currentOptions gameData state)
          in
            if picked < 1 || picked > optionCount then do
              log ("Invalid option. Available options:\n" <> optionsText gameData state)
              log "0. quit"
              runLoop state
            else
              runChoice picked state

runLoop :: GameState -> Effect Unit
runLoop state = do
  printState state
  choice <- promptLine "> "
  handleInput choice state

main :: Effect Unit
main = do
  log "Game API CLI"
  let optionCount = show (Array.length (currentOptions gameData initialState))
  log ("Pick an option number and press Enter (0-" <> optionCount <> ")")
  runLoop initialState
