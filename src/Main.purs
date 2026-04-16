module Main where

import Prelude

import Effect (Effect)
import Effect.Console (log)
import Game.API (GameState, availableCommandsText, describeLocation, handleTextInput, initialState)

printState :: GameState -> Effect Unit
printState state = do
  log (describeLocation state)
  log ("Available commands: " <> availableCommandsText state)

runCommand :: String -> GameState -> Effect GameState
runCommand input state = do
  log ("> " <> input)
  let result = handleTextInput input state
  log result.reply
  printState result.state
  pure result.state

main :: Effect Unit
main = do
  log "Game API text-mode demo"
  let state0 = initialState
  printState state0

  state1 <- runCommand "drink water" state0
  state2 <- runCommand "exit" state1
  _ <- runCommand "talk to dog" state2

  pure unit
