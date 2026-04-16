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
      map _.label (currentOptions gameData start) `shouldEqual` [ "drink water", "exit to Main Street", "view notebook" ]

      let afterExit = selectOption gameData 2 start
      afterExit.reply `shouldEqual` "You move to Main Street."
      afterExit.state.location.name `shouldEqual` "Main Street"
      map _.label (currentOptions gameData afterExit.state) `shouldEqual` [ "enter home", "talk to dog", "interview resident", "view notebook" ]

    it "dog dialogue has options and woofs" do
      let start = initialState
      let afterExit = selectOption gameData 2 start
      let talkDog = selectOption gameData 2 afterExit.state

      talkDog.reply `shouldEqual` "woof!"
      map _.label (currentOptions gameData talkDog.state) `shouldEqual` [ "pet the dog", "leave conversation" ]

      let petDog = selectOption gameData 1 talkDog.state
      petDog.reply `shouldEqual` "woof!"

      map _.label (currentOptions gameData talkDog.state) `shouldEqual` [ "pet the dog", "leave conversation" ]

    it "notebook opens as a submenu with people and stories" do
      let start = initialState

      let openedNotebook = selectOption gameData 3 start
      openedNotebook.reply `shouldEqual` "Notebook opened. Choose a section."
      map _.label (currentOptions gameData openedNotebook.state) `shouldEqual` [ "people", "stories", "close notebook" ]

      let peopleAtStart = selectOption gameData 1 openedNotebook.state
      peopleAtStart.reply `shouldEqual` "People\nnone"

      let storiesAtStart = selectOption gameData 2 openedNotebook.state
      storiesAtStart.reply `shouldEqual` "Stories\nempty"

      let closedNotebook = selectOption gameData 3 openedNotebook.state
      closedNotebook.reply `shouldEqual` "You close the notebook."
      map _.label (currentOptions gameData closedNotebook.state) `shouldEqual` [ "drink water", "exit to Main Street", "view notebook" ]

      let afterExit = selectOption gameData 2 start
      let afterTalk = selectOption gameData 2 afterExit.state
      let invalidNotebookInDialogue = selectOption gameData 3 afterTalk.state
      invalidNotebookInDialogue.reply `shouldEqual` "Invalid option. Available options: 1. pet the dog, 2. leave conversation"

      let afterLeavingDialogue = selectOption gameData 2 afterTalk.state
      let notebookAfterMeeting = selectOption gameData 4 afterLeavingDialogue.state
      let peopleAfterMeeting = selectOption gameData 1 notebookAfterMeeting.state

      peopleAfterMeeting.reply `shouldEqual` "People\nDog: lives on Main Street and replies 'woof!'"

    it "player can interview the main street resident" do
      let start = initialState
      let afterExit = selectOption gameData 2 start
      let interview = selectOption gameData 3 afterExit.state

      interview.reply `shouldEqual` "good morning"
      map _.label (currentOptions gameData interview.state) `shouldEqual` [ "ask about this morning", "ask about the neighborhood", "ask for name", "leave conversation" ]

      let question = selectOption gameData 1 interview.state
      question.reply `shouldEqual` "I heard a loud noise near the square this morning."

      let neighborhood = selectOption gameData 2 interview.state
      neighborhood.reply `shouldEqual` "People are friendly here, but everyone is a bit tense today."

      let goodbye = selectOption gameData 4 interview.state
      goodbye.reply `shouldEqual` "Goodbye!"
      map _.label (currentOptions gameData goodbye.state) `shouldEqual` [ "enter home", "talk to dog", "interview resident", "view notebook" ]

      let notebook = selectOption gameData 4 goodbye.state
      let people = selectOption gameData 1 notebook.state
      people.reply `shouldEqual` "People\nResident: heard a loud noise near the square this morning."

    it "text command parsing is disabled" do
      let start = initialState
      let result = handleTextInput gameData "exit" start
      result.reply `shouldEqual` "Text parsing is disabled. Pick one of the available options instead: 1. drink water, 2. exit to Main Street, 3. view notebook"
