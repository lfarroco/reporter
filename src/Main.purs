module Main where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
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

runChoices :: Array Int -> GameState -> Effect GameState
runChoices picks initialState' = go 0 initialState'
  where
  go idx state =
    case Array.index picks idx of
      Nothing -> pure state
      Just pick -> do
        nextState <- runChoice pick state
        go (idx + 1) nextState

main :: Effect Unit
main = do
  log "Game API text-mode demo"
  let state0 = initialState
  printState state0

  let scriptedChoices = [ 1, 2, 2, 2, 3, 1, 4 ]
  _ <- runChoices scriptedChoices state0

  pure unit
