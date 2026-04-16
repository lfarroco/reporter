module Main where

import Prelude

import Effect (Effect)
import Effect.Console (log)
import Game.API (GameState, currentOptions, describeLocation, optionsText, selectOption)
import Game.Data (gameData, initialState)

printState :: GameState -> Effect Unit
printState state = do
  log (describeLocation gameData state)
  log ("Available options: " <> optionsText gameData state)

runChoice :: Int -> GameState -> Effect GameState
runChoice picked state = do
  let labels = map _.label (currentOptions gameData state)
  log ("> pick option " <> show picked)
  log ("Option labels: " <> show labels)
  let result = selectOption gameData picked state
  log result.reply
  printState result.state
  pure result.state

main :: Effect Unit
main = do
  log "Game API text-mode demo"
  let state0 = initialState
  printState state0

  state1 <- runChoice 1 state0
  state2 <- runChoice 2 state1
  state3 <- runChoice 2 state2
  state4 <- runChoice 2 state3
  state5 <- runChoice 3 state4
  state6 <- runChoice 1 state5
  _ <- runChoice 4 state6

  pure unit
