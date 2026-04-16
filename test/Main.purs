module Test.Main where

import Prelude

import Effect (Effect)
import Effect.Aff (launchAff_)
import Game.API
  ( Command(..)
  , availableCommands
  , handleTextInput
  , initialState
  )
import Test.Spec (describe, it)
import Test.Spec.Assertions (shouldEqual)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner (runSpec)

main :: Effect Unit
main = launchAff_ $ runSpec [ consoleReporter ] do
  describe "Game.API" do
    it "starts in house and can exit to main street" do
      let start = initialState
      availableCommands start `shouldEqual` [ DrinkWater, ExitHome ]

      let afterExit = handleTextInput "exit" start
      afterExit.reply `shouldEqual` "You exit your home and walk into the main street."
      afterExit.state.location.name `shouldEqual` "Main Street"

    it "dog replies woof in main street" do
      let start = initialState
      let afterExit = handleTextInput "exit" start
      let dog = handleTextInput "talk to dog" afterExit.state
      dog.reply `shouldEqual` "woof!"
