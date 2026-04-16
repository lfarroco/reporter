module Test.Main where

import Prelude

import Effect (Effect)
import Effect.Aff (launchAff_)
import Game.API
  ( currentOptions
  , handleTextInput
  , selectOption
  )
import Game.Data (gameData, initialState)
import Test.Spec (describe, it)
import Test.Spec.Assertions (shouldEqual)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner (runSpec)

main :: Effect Unit
main = launchAff_ $ runSpec [ consoleReporter ] do
  describe "Game.API" do
    it "starts with location options and can move by picking an option" do
      let start = initialState
      map _.label (currentOptions gameData start) `shouldEqual` [ "drink water", "exit to Main Street" ]

      let afterExit = selectOption gameData 2 start
      afterExit.reply `shouldEqual` "You move to Main Street."
      afterExit.state.location.name `shouldEqual` "Main Street"

    it "dog dialogue has options and woofs" do
      let start = initialState
      let afterExit = selectOption gameData 2 start
      let talkDog = selectOption gameData 2 afterExit.state

      talkDog.reply `shouldEqual` "woof!"
      map _.label (currentOptions gameData talkDog.state) `shouldEqual` [ "pet the dog", "leave conversation" ]

      let petDog = selectOption gameData 1 talkDog.state
      petDog.reply `shouldEqual` "woof!"

    it "text command parsing is disabled" do
      let start = initialState
      let result = handleTextInput gameData "exit" start
      result.reply `shouldEqual` "Text parsing is disabled. Pick one of the available options instead: 1. drink water, 2. exit to Main Street"
