module Test.Main where

import Prelude

import Effect (Effect)
import Effect.Aff (launchAff_)
import Game.API
  ( currentOptions
  , handleTextInput
  , describeLocation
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
    it "starts in the player office and can move across the phase 1 map" do
      let start = initialState
      start.location.name `shouldEqual` "Player Office"
      map _.label (currentOptions gameData start) `shouldEqual`
        [ "review the bed and sleep until the next shift", "head to Town Square", "view notebook" ]

      let atSquare = selectOption gameData 2 start
      atSquare.reply `shouldEqual` "You move to Town Square."
      atSquare.state.location.name `shouldEqual` "Town Square"
      map _.label (currentOptions gameData atSquare.state) `shouldEqual`
        [ "return to Player Office", "walk to Marina", "visit Mayor Office", "view notebook" ]

      let atMarina = selectOption gameData 2 atSquare.state
      atMarina.reply `shouldEqual` "You move to Marina."
      atMarina.state.location.name `shouldEqual` "Marina"
      map _.label (currentOptions gameData atMarina.state) `shouldEqual`
        [ "walk back to Town Square", "talk to dock worker", "inspect the locked warehouse gate", "view notebook" ]

    it "sleep toggles day and night in the player office" do
      let start = initialState
      describeLocation gameData start `shouldEqual`
        "Time: Day\nLocation: Player Office\nYour office is cramped but functional. A typewriter sits on the desk, and the bed is the only way to push the investigation into the next shift."

      let afterSleep = selectOption gameData 1 start
      afterSleep.reply `shouldEqual` "You sleep for a while. It is now night."
      describeLocation gameData afterSleep.state `shouldEqual`
        "Time: Night\nLocation: Player Office\nThe office is lit by a tired desk lamp. The bed looks more tempting than the stack of notes beside the typewriter."

      let nightSquare = selectOption gameData 2 afterSleep.state
      map _.label (currentOptions gameData nightSquare.state) `shouldEqual`
        [ "return to Player Office", "walk to Marina", "visit Mayor Office", "talk to dock worker", "view notebook" ]

      let backToDay = selectOption gameData 1 afterSleep.state
      backToDay.reply `shouldEqual` "You sleep for a while. It is now day."

    it "dock worker and mayor appear on their schedules with updated dialogue" do
      let start = initialState
      let atSquare = selectOption gameData 2 start
      let atMarina = selectOption gameData 2 atSquare.state
      let talkDockWorker = selectOption gameData 2 atMarina.state

      talkDockWorker.reply `shouldEqual`
        "You looking into the marina noise too? I heard the crates shift long after sunset."
      map _.label (currentOptions gameData talkDockWorker.state) `shouldEqual`
        [ "show your press credentials", "ask about last night", "ask about the crates", "ask about the mayor", "leave conversation" ]

      let buildTrust = selectOption gameData 1 talkDockWorker.state
      buildTrust.reply `shouldEqual`
        "All right, maybe you're serious about this. I'll tell you what I heard if you don't burn me in print."
      map _.label (currentOptions gameData buildTrust.state) `shouldEqual`
        [ "show your press credentials", "ask about last night", "ask about the crates", "ask about the mayor", "ask who signed for the crates", "ask for warehouse access", "leave conversation" ]

      let dockWorkerAnswer = selectOption gameData 2 buildTrust.state
      dockWorkerAnswer.reply `shouldEqual`
        "After dark I heard chains drag and a truck leave with its lights off. That's not normal unloading.\nNew fact discovered: The dock worker heard chains drag and a truck leave the marina after dark with its lights off."

      let leaveDockWorker = selectOption gameData 7 buildTrust.state
      map _.label (currentOptions gameData leaveDockWorker.state) `shouldEqual`
        [ "walk back to Town Square", "talk to dock worker", "inspect the locked warehouse gate", "view notebook" ]

      let backToSquare = selectOption gameData 1 leaveDockWorker.state
      let atMayorOffice = selectOption gameData 3 backToSquare.state
      map _.label (currentOptions gameData atMayorOffice.state) `shouldEqual`
        [ "walk back to Town Square", "talk to mayor", "view notebook" ]

      let talkMayor = selectOption gameData 2 atMayorOffice.state
      talkMayor.reply `shouldEqual` "If this is about the marina, I expect you to report carefully."
      map _.label (currentOptions gameData talkMayor.state) `shouldEqual`
        [ "ask about the marina", "ask about the noise complaint", "ask about public records", "leave conversation" ]

    it "notebook opens as a submenu with people and stories" do
      let start = initialState

      let openedNotebook = selectOption gameData 3 start
      openedNotebook.reply `shouldEqual` "Notebook opened. Choose a section."
      map _.label (currentOptions gameData openedNotebook.state) `shouldEqual` [ "people", "evidence", "stories", "close notebook" ]

      let peopleAtStart = selectOption gameData 1 openedNotebook.state
      peopleAtStart.reply `shouldEqual` "People\nnone"

      let evidenceAtStart = selectOption gameData 2 openedNotebook.state
      evidenceAtStart.reply `shouldEqual` "Evidence\nnone"

      let storiesAtStart = selectOption gameData 3 openedNotebook.state
      storiesAtStart.reply `shouldEqual`
        "Stories\nThe mayor is smuggling goods through the marina (confidence: 0.5) | The dock worker is running an unauthorized side operation (confidence: 0.5) | The noise was routine maintenance (confidence: 0.5)"

      let closedNotebook = selectOption gameData 4 openedNotebook.state
      closedNotebook.reply `shouldEqual` "You close the notebook."
      map _.label (currentOptions gameData closedNotebook.state) `shouldEqual`
        [ "review the bed and sleep until the next shift", "head to Town Square", "view notebook" ]

    it "dialogue can discover a fact and the evidence notebook records it once" do
      let start = initialState
      let atSquare = selectOption gameData 2 start
      let atMarina = selectOption gameData 2 atSquare.state
      let talkDockWorker = selectOption gameData 2 atMarina.state
      let firstFact = selectOption gameData 2 talkDockWorker.state

      firstFact.reply `shouldEqual`
        "After dark I heard chains drag and a truck leave with its lights off. That's not normal unloading.\nNew fact discovered: The dock worker heard chains drag and a truck leave the marina after dark with its lights off."

      let duplicateFact = selectOption gameData 2 firstFact.state
      duplicateFact.reply `shouldEqual`
        "After dark I heard chains drag and a truck leave with its lights off. That's not normal unloading."

      let leaveDockWorker = selectOption gameData 5 duplicateFact.state
      let openNotebook = selectOption gameData 4 leaveDockWorker.state
      let showEvidence = selectOption gameData 2 openNotebook.state
      showEvidence.reply `shouldEqual`
        "Evidence\ninterview: The dock worker heard chains drag and a truck leave the marina after dark with its lights off."

    it "warehouse access is item gated and the camera can produce photo evidence at night" do
      let start = initialState
      let atSquare = selectOption gameData 2 start
      let atMarina = selectOption gameData 2 atSquare.state
      map _.label (currentOptions gameData atMarina.state) `shouldEqual`
        [ "walk back to Town Square", "talk to dock worker", "inspect the locked warehouse gate", "view notebook" ]

      let talkDockWorker = selectOption gameData 2 atMarina.state
      let buildTrust = selectOption gameData 1 talkDockWorker.state
      let getKey = selectOption gameData 6 buildTrust.state
      getKey.reply `shouldEqual`
        "Fine. Take this rusty key, but if anyone asks, you got it from the lock itself.\nNew item acquired: Rusty Key"

      let leaveDockWorker = selectOption gameData 7 getKey.state
      map _.label (currentOptions gameData leaveDockWorker.state) `shouldEqual`
        [ "walk back to Town Square", "talk to dock worker", "unlock Marina Warehouse", "view notebook" ]

      let enterWarehouse = selectOption gameData 3 leaveDockWorker.state
      enterWarehouse.reply `shouldEqual` "You move to Marina Warehouse."
      enterWarehouse.state.location.name `shouldEqual` "Marina Warehouse"

      let nightStart = selectOption gameData 1 start
      let nightSquare = selectOption gameData 2 nightStart.state
      let nightMarina = selectOption gameData 2 nightSquare.state
      map _.label (currentOptions gameData nightMarina.state) `shouldEqual`
        [ "walk back to Town Square", "inspect the locked warehouse gate", "photograph the crates through the fence", "view notebook" ]

      let photo = selectOption gameData 3 nightMarina.state
      photo.reply `shouldEqual`
        "You line up a shot through the marina fence and catch the unmarked crates in the frame.\nNew fact discovered: A nighttime photo captures unmarked crates stacked behind the marina fence."

      let notebook = selectOption gameData 4 photo.state
      let evidence = selectOption gameData 2 notebook.state
      evidence.reply `shouldEqual`
        "Evidence\nphoto: A nighttime photo captures unmarked crates stacked behind the marina fence."

    it "story confidence updates as supporting and refuting facts are discovered" do
      let start = initialState
      let atSquare = selectOption gameData 2 start
      let atMarina = selectOption gameData 2 atSquare.state
      let talkDockWorker = selectOption gameData 2 atMarina.state
      let discoverSupport = selectOption gameData 2 talkDockWorker.state

      let leaveDockWorker = selectOption gameData 5 discoverSupport.state
      let openNotebook = selectOption gameData 4 leaveDockWorker.state
      let storiesAfterSupport = selectOption gameData 3 openNotebook.state
      storiesAfterSupport.reply `shouldEqual`
        "Stories\nThe mayor is smuggling goods through the marina (confidence: 1.0) | The dock worker is running an unauthorized side operation (confidence: 0.5) | The noise was routine maintenance (confidence: 0.5)"

      let backToSquare = selectOption gameData 1 leaveDockWorker.state
      let atMayorOffice = selectOption gameData 3 backToSquare.state
      let talkMayor = selectOption gameData 2 atMayorOffice.state
      let discoverRefute = selectOption gameData 2 talkMayor.state
      let leaveMayor = selectOption gameData 4 discoverRefute.state
      let openNotebookAgain = selectOption gameData 3 leaveMayor.state
      let storiesAfterRefute = selectOption gameData 3 openNotebookAgain.state
      storiesAfterRefute.reply `shouldEqual`
        "Stories\nThe mayor is smuggling goods through the marina (confidence: 0.6956521739130436) | The dock worker is running an unauthorized side operation (confidence: 0.5) | The noise was routine maintenance (confidence: 0.0)"

    it "rejects moves between locations that are not connected" do
      let start = initialState
      let invalidMove = selectOption gameData 4 start
      invalidMove.reply `shouldEqual` "Invalid option. Available options: 1. review the bed and sleep until the next shift, 2. head to Town Square, 3. view notebook"

    it "text command parsing is disabled" do
      let start = initialState
      let result = handleTextInput gameData "exit" start
      result.reply `shouldEqual` "Text parsing is disabled. Pick one of the available options instead: 1. review the bed and sleep until the next shift, 2. head to Town Square, 3. view notebook"
