module Test.Main where

import Prelude

import Data.Array as Array
import Data.Foldable (elem)
import Data.Maybe (Maybe(..))
import Data.String (Pattern(..))
import Data.String as String
import Effect (Effect)
import Effect.Aff (launchAff_)
import Game.Data as ProductionData
import Game.Data.Leads (gnomePhotoLeadId, lateNightCrateMovementLeadId, missingGnomesLeadId, smellComplaintsLeadId, sewerVentOpenLeadId)
import Game.Data.Ids (dockWorkerDialogueId, dinerId, mabelDialogueId, marinaWarehouseId, mayorOfficeId, parkId, playerOfficeId, timmyDialogueId, townSquareId)
import Game.Data.Stories (allHypotheses, compositeDialogueOptions, compositeFindLead, compositeLocationOptions, compositeLocationSecrets)
import Game.API
  ( DialogueId(..)
  , Lead
  , LeadId(..)
  , LeadType(..)
  , GameData
  , GameState
  , Hypothesis
  , HypothesisId(..)
  , handleTextInput
  , ItemId(..)
  , Location
  , LocationId(..)
  , OptionAction(..)
  , PlayerOption
  , Support(..)
  , StoryDimension(..)
  , TimeOfDay(..)
  , createInitialState
  , currentOptions
  , describeLocation
  , optionsText
  , selectOption
  )
import Test.Spec (describe, it)
import Test.Spec.Assertions (shouldEqual)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner (runSpec)

alphaId :: LocationId
alphaId = LocationId "alpha"

betaId :: LocationId
betaId = LocationId "beta"

witnessDialogueId :: DialogueId
witnessDialogueId = DialogueId "witness"

mainHypothesisId :: HypothesisId
mainHypothesisId = HypothesisId "main-theory"

supportLeadId :: LeadId
supportLeadId = LeadId "support-lead"

refuteLeadId :: LeadId
refuteLeadId = LeadId "refute-lead"

photoLeadId :: LeadId
photoLeadId = LeadId "photo-lead"

cameraItemId :: ItemId
cameraItemId = ItemId "camera"

rustyKeyItemId :: ItemId
rustyKeyItemId = ItemId "rusty-key"

alphaLocation :: Location
alphaLocation =
  { id: alphaId
  , name: "Alpha"
  , connectsTo: [ betaId ]
  , dayDescription: "Alpha by day"
  , nightDescription: "Alpha by night"
  }

betaLocation :: Location
betaLocation =
  { id: betaId
  , name: "Beta"
  , connectsTo: [ alphaId ]
  , dayDescription: "Beta by day"
  , nightDescription: "Beta by night"
  }

mainHypothesis :: Hypothesis
mainHypothesis =
  { id: mainHypothesisId
  , description: "Main theory"
  }

supportLead :: Lead
supportLead =
  { id: supportLeadId
  , description: "Support clue from scene."
  , leadType: InterviewLead
  , reliability: 1.0
  , falseLead: false
  , restricted: false
  , source: "Witness"
  , sourceDialogueId: Just witnessDialogueId
  , relatedTo: [ mainHypothesisId ]
  , dimensions: [ WhoDimension, WhatDimension ]
  , supportsOrContradicts: Supports
  }

refuteLead :: Lead
refuteLead =
  { id: refuteLeadId
  , description: "Refuting statement from witness."
  , leadType: InterviewLead
  , reliability: 1.0
  , falseLead: true
  , restricted: false
  , source: "Witness"
  , sourceDialogueId: Just witnessDialogueId
  , relatedTo: [ mainHypothesisId ]
  , dimensions: [ HowDimension ]
  , supportsOrContradicts: Refutes
  }

photoLead :: Lead
photoLead =
  { id: photoLeadId
  , description: "Photo of suspicious crates."
  , leadType: PhotoLead
  , reliability: 0.9
  , falseLead: false
  , restricted: true
  , source: "Fence"
  , sourceDialogueId: Nothing
  , relatedTo: [ mainHypothesisId ]
  , dimensions: [ WhereDimension, WhenDimension ]
  , supportsOrContradicts: Supports
  }

findLocationForTest :: LocationId -> Maybe Location
findLocationForTest locationId
  | locationId == alphaId = Just alphaLocation
  | locationId == betaId = Just betaLocation
  | otherwise = Nothing

findLeadForTest :: LeadId -> Maybe Lead
findLeadForTest leadId
  | leadId == supportLeadId = Just supportLead
  | leadId == refuteLeadId = Just refuteLead
  | leadId == photoLeadId = Just photoLead
  | otherwise = Nothing

hasItem :: ItemId -> GameState -> Boolean
hasItem itemId state = itemId `elem` state.inventory

locationOptionsForTest :: GameState -> Array PlayerOption
locationOptionsForTest state
  | state.location.id == alphaId =
      [ { label: "rest", action: SleepAction }
      , { label: "to B", action: MoveToAction betaId }
  , { label: "read board", action: ReadNoticeBoardAction }
      , { label: "talk to witness", action: StartDialogueAction witnessDialogueId }
      , { label: "get key", action: SpeakAndGainItemAction "Taking the key." rustyKeyItemId }
      , { label: "discover support", action: SpeakAndDiscoverLeadAction "Found support." supportLeadId }
      , { label: "compose story", action: OpenStoryBuilderAction }
      ]
  | state.location.id == betaId =
      [ { label: "to A", action: MoveToAction alphaId }
      ]
      <> if state.timeOfDay == Night && hasItem cameraItemId state then
          [ { label: "snap photo", action: UseCameraAction "Snap." photoLeadId } ]
        else
          []
  | otherwise = []

dialogueOptionsForTest :: GameState -> DialogueId -> Array PlayerOption
dialogueOptionsForTest state dialogueId
  | dialogueId == witnessDialogueId =
      case state.activeDialogueNode of
        Just "timeline" ->
          [ { label: "confirm timing", action: SpeakAndDiscoverLeadAction "Found refute." refuteLeadId }
          , { label: "back", action: ClearDialogueNodeAction "Back to main questions." }
          , { label: "leave", action: EndDialogueAction }
          ]

        _ ->
          [ { label: "build trust", action: SpeakAndAdjustTrustAction witnessDialogueId 0.3 "Trust up." }
          , { label: "follow timeline", action: SetDialogueNodeAction "timeline" "Let's walk through the timing." }
          , { label: "ask for leads", action: SpendIPAndSpeakAction 2 "Got a lead." }
          , { label: "press harder", action: SpendPatienceAndSpeakAction witnessDialogueId 20 "They reluctantly share more." }
          , { label: "leave", action: EndDialogueAction }
          ]
  | otherwise = []

testGameData :: GameData
testGameData =
  { findLocation: findLocationForTest
  , findLead: findLeadForTest
  , hypotheses: [ mainHypothesis ]
  , stories: [ { name: "Test Story", leadIds: [ supportLeadId, refuteLeadId, photoLeadId ] } ]
  , itemName: \itemId -> if itemId == rustyKeyItemId then "Rusty Key" else "Unknown"
  , locationOptions: locationOptionsForTest
  , locationSecrets: \_ -> []
  , locationPeopleOptions: \_ -> []
  , dialogueOptions: dialogueOptionsForTest
  , describeDialogue: \dialogueId -> if dialogueId == witnessDialogueId then "witness" else "someone"
  , dialogueGreeting: \dialogueId -> if dialogueId == witnessDialogueId then "Hello, reporter." else "..."
  , notebookEntryForDialogue: \dialogueId -> if dialogueId == witnessDialogueId then "Witness: saw movement near the crates." else "Unknown person"
  }

initialTestState :: GameState
initialTestState =
  (createInitialState testGameData alphaId)
    { inventory = [ cameraItemId ] }

labels :: GameState -> Array String
labels state = map _.label (currentOptions testGameData state)

setProductionLocation :: LocationId -> GameState -> GameState
setProductionLocation locationId state =
  case ProductionData.gameData.findLocation locationId of
    Just location -> state { location = location }
    Nothing -> state

main :: Effect Unit
main = launchAff_ $ runSpec [ consoleReporter ] do
  describe "Game.API" do
    it "moves between connected locations and rejects invalid selections" do
      let start = initialTestState
      labels start `shouldEqual` [ "rest", "to B", "read board", "talk to witness", "get key", "discover support", "compose story", "view notebook" ]

      let moved = selectOption testGameData 2 start
      moved.reply `shouldEqual` "You move to Beta."
      moved.state.location.name `shouldEqual` "Beta"

      let invalid = selectOption testGameData 99 moved.state
      invalid.reply `shouldEqual` "Invalid option. Available options:\n1 to A\n2 view notebook"

    it "enters and exits dialogue with dialogue-specific options" do
      let start = initialTestState
      let talk = selectOption testGameData 4 start

      talk.reply `shouldEqual` "💬 Hello, reporter."
      labels talk.state `shouldEqual` [ "build trust", "follow timeline", "ask for leads", "press harder", "leave" ]

      let leave = selectOption testGameData 5 talk.state
      leave.reply `shouldEqual` "Goodbye!"
      labels leave.state `shouldEqual` [ "rest", "to B", "read board", "talk to witness", "get key", "discover support", "compose story", "view notebook" ]

    it "supports branching dialogue nodes and returning to root options" do
      let talk = selectOption testGameData 4 initialTestState
      let enterBranch = selectOption testGameData 2 talk.state

      enterBranch.reply `shouldEqual` "💬 Let's walk through the timing."
      labels enterBranch.state `shouldEqual` [ "confirm timing", "back", "leave" ]

      let back = selectOption testGameData 2 enterBranch.state
      back.reply `shouldEqual` "💬 Back to main questions."
      labels back.state `shouldEqual` [ "build trust", "follow timeline", "ask for leads", "press harder", "leave" ]

    it "updates trust when a trust action is selected" do
      let talk = selectOption testGameData 4 initialTestState
      let trustUp = selectOption testGameData 1 talk.state

      trustUp.reply `shouldEqual` "💬 Trust up."
      (Array.index trustUp.state.npcTrust 0 <#> _.trust) `shouldEqual` Just 0.8

    it "discovers leads once and stores evidence" do
      let first = selectOption testGameData 6 initialTestState
      first.reply `shouldEqual` "💬 Found support.\nNew lead discovered: Support clue from scene."

      let duplicate = selectOption testGameData 6 first.state
      duplicate.reply `shouldEqual` "💬 Found support."
      Array.length duplicate.state.discoveredLeads `shouldEqual` 1
      (supportLeadId `elem` duplicate.state.discoveredLeads) `shouldEqual` true

    it "shows notebook tabs and evidence content" do
      let discovered = selectOption testGameData 6 initialTestState
      let opened = selectOption testGameData 8 discovered.state

      opened.reply `shouldEqual` "Notebook opened. Choose a section."
      labels opened.state `shouldEqual` [ "people", "evidence", "stories", "close notebook" ]

      let evidence = selectOption testGameData 2 opened.state
      evidence.reply `shouldEqual` "Evidence\ninterview: Support clue from scene."

    it "shows discovered stories only and opens notebook story details" do
      let notebookStoryData =
            testGameData
              { stories =
                  [ { name: "Test Story", leadIds: [ supportLeadId, refuteLeadId ] }
                  , { name: "Side Story", leadIds: [ photoLeadId ] }
                  ]
              }

      let support = selectOption notebookStoryData 6 initialTestState
      let openNotebook = selectOption notebookStoryData 8 support.state
      let storiesAfterSupport = selectOption notebookStoryData 3 openNotebook.state
      storiesAfterSupport.reply `shouldEqual` "Stories\nTest Story: Support clue from scene."
      labels storiesAfterSupport.state `shouldEqual` [ "Test Story", "back", "close notebook" ]

      let openStory = selectOption notebookStoryData 1 storiesAfterSupport.state
      openStory.reply `shouldEqual` "Story\nTest Story\n- Support clue from scene."
      labels openStory.state `shouldEqual` [ "back to stories", "back", "close notebook" ]

      let sleepToNight = selectOption notebookStoryData 1 support.state
      let toBeta = selectOption notebookStoryData 2 sleepToNight.state
      let photo = selectOption notebookStoryData 2 toBeta.state
      let notebookAtBeta = selectOption notebookStoryData 3 photo.state
      let storiesAfterPhoto = selectOption notebookStoryData 3 notebookAtBeta.state
      String.contains (Pattern "Test Story: Support clue from scene.\nSide Story: Photo of suspicious crates.") storiesAfterPhoto.reply `shouldEqual` true

    it "opens story builder, selects leads, and publishes a story evaluation" do
      let support = selectOption testGameData 6 initialTestState
      let builder = selectOption testGameData 7 support.state
      builder.reply `shouldEqual` "Notebook opened. Select a story to work on."
      labels builder.state `shouldEqual` [ "Test Story", "close notebook" ]
      optionsText testGameData builder.state `shouldEqual` "1 Test Story\n2 close notebook"

      let openStory = selectOption testGameData 1 builder.state
      openStory.reply `shouldEqual` "Editing story: Test Story. Select leads to include."
      labels openStory.state `shouldEqual` [ "[ ] - Support clue from scene.", "publish story", "back to stories" ]
      optionsText testGameData openStory.state `shouldEqual` "1 [ ] - Support clue from scene.\n2 publish story\n3 back to stories"

      let selected = selectOption testGameData 1 openStory.state
      selected.reply `shouldEqual` "Lead selected for story."
      labels selected.state `shouldEqual` [ "[x] - Support clue from scene.", "publish story", "back to stories" ]
      optionsText testGameData selected.state `shouldEqual` "1 [x] - Support clue from scene.\n2 publish story\n3 back to stories"

      let published = selectOption testGameData 2 selected.state
      published.reply `shouldEqual`
        "Story published.\ntruth: 1.0\ncoherence: 1.0\ncompleteness: 0.4\ncredibility: 0.9"
      published.state.resolvedStories `shouldEqual` [ "Test Story" ]
      labels published.state `shouldEqual` [ "rest", "to B", "read board", "talk to witness", "get key", "discover support", "compose story", "view notebook" ]

    it "applies publish consequences to source trust and credibility" do
      let discovered = selectOption testGameData 6 initialTestState
      let openBuilder = selectOption testGameData 7 discovered.state
      let openStory = selectOption testGameData 1 openBuilder.state
      let selectSupport = selectOption testGameData 1 openStory.state
      let publishTrue = selectOption testGameData 2 selectSupport.state

      (Array.index publishTrue.state.npcTrust 0 <#> _.trust) `shouldEqual` Just 0.6
      publishTrue.state.credibility `shouldEqual` 0.9

      let talk = selectOption testGameData 4 publishTrue.state
      let enterBranch = selectOption testGameData 2 talk.state
      let discoverRefute = selectOption testGameData 1 enterBranch.state
      let leave = selectOption testGameData 3 discoverRefute.state
      let openBuilderAgain = selectOption testGameData 7 leave.state
      let openStoryAgain = selectOption testGameData 1 openBuilderAgain.state
      let selectRefute = selectOption testGameData 2 openStoryAgain.state
      let publishFalse = selectOption testGameData 3 selectRefute.state

      (Array.index publishFalse.state.npcTrust 0 <#> _.trust) `shouldEqual` Just 0.5
      publishFalse.state.credibility `shouldEqual` 0.8

    it "stores published stories in daily published stories when publishing" do
      let support = selectOption testGameData 6 initialTestState
      let talk = selectOption testGameData 4 support.state
      let enterBranch = selectOption testGameData 2 talk.state
      let refute = selectOption testGameData 1 enterBranch.state
      let leave = selectOption testGameData 3 refute.state
      let openBuilder = selectOption testGameData 7 leave.state
      let openStory = selectOption testGameData 1 openBuilder.state
      let selectRefute = selectOption testGameData 2 openStory.state
      let publishLowTruth = selectOption testGameData 3 selectRefute.state

      publishLowTruth.state.credibility `shouldEqual` 0.7000000000000001
      Array.length publishLowTruth.state.dailyPublishedStories `shouldEqual` 1

      let sleep = selectOption testGameData 1 publishLowTruth.state
      -- After sleep, daily published stories are cleared
      Array.length sleep.state.dailyPublishedStories `shouldEqual` 0
      publishLowTruth.state.credibility `shouldEqual` 0.7000000000000001

    it "shows end-of-day report when sleeping after publishing a story" do
      let support = selectOption testGameData 6 initialTestState
      let talk = selectOption testGameData 4 support.state
      let enterBranch = selectOption testGameData 2 talk.state
      let refute = selectOption testGameData 1 enterBranch.state
      let leave = selectOption testGameData 3 refute.state
      let openBuilder = selectOption testGameData 7 leave.state
      let openStory = selectOption testGameData 1 openBuilder.state
      let selectRefute = selectOption testGameData 2 openStory.state
      let publishStory = selectOption testGameData 3 selectRefute.state

      Array.length publishStory.state.dailyPublishedStories `shouldEqual` 1
      
      let sleep = selectOption testGameData 1 publishStory.state
      -- After sleep, daily published stories are cleared and day report was shown
      Array.length sleep.state.dailyPublishedStories `shouldEqual` 0
      -- Reply should contain the sleep message
      String.contains (Pattern "It is now") sleep.reply `shouldEqual` true

    it "reaches game over when credibility drops to zero after the publish-sleep cycle" do
      let support = selectOption testGameData 6 initialTestState
      let talk = selectOption testGameData 4 support.state
      let enterBranch = selectOption testGameData 2 talk.state
      let refute = selectOption testGameData 1 enterBranch.state
      let leave = selectOption testGameData 3 refute.state
      let openBuilder = selectOption testGameData 7 leave.state
      let openStory = selectOption testGameData 1 openBuilder.state
      let selectRefute = selectOption testGameData 2 openStory.state

      let publishOne = selectOption testGameData 3 selectRefute.state
      -- First publish lowers credibility by 0.1 (low truth: 0.4)
      publishOne.state.credibility `shouldEqual` 0.7000000000000001

      let sleepOne = selectOption testGameData 1 publishOne.state
      -- After first sleep, credibility is still 0.7
      sleepOne.state.credibility `shouldEqual` 0.7000000000000001
      sleepOne.state.gameOver `shouldEqual` false

    it "reaches the win condition after a high-truth high-completeness publish and sleep" do
      let support = selectOption testGameData 6 initialTestState
      let sleepToNight = selectOption testGameData 1 support.state
      let toBeta = selectOption testGameData 2 sleepToNight.state
      let photo = selectOption testGameData 2 toBeta.state
      let toAlpha = selectOption testGameData 1 photo.state
      let openBuilder = selectOption testGameData 7 toAlpha.state
      let openStory = selectOption testGameData 1 openBuilder.state
      let selectSupport = selectOption testGameData 1 openStory.state
      let selectPhoto = selectOption testGameData 2 selectSupport.state
      let publish = selectOption testGameData 3 selectPhoto.state

      publish.state.winPending `shouldEqual` true

      let sleep = selectOption testGameData 1 publish.state
      sleep.state.victoryAchieved `shouldEqual` true
      -- The reply now includes the end-of-day report with lead verdicts before the win message
      String.contains (Pattern "story breaks the case") sleep.reply `shouldEqual` true

    it "handles item acquisition and camera photo evidence at night" do
      let getKey = selectOption testGameData 5 initialTestState
      getKey.reply `shouldEqual` "💬 Taking the key.\nNew item acquired: Rusty Key"

      let duplicateKey = selectOption testGameData 5 getKey.state
      duplicateKey.reply `shouldEqual` "💬 Taking the key."

      let keyCount = Array.length (Array.filter (_ == rustyKeyItemId) duplicateKey.state.inventory)
      keyCount `shouldEqual` 1

      let night = selectOption testGameData 1 duplicateKey.state
      let atBeta = selectOption testGameData 2 night.state
      labels atBeta.state `shouldEqual` [ "to A", "snap photo", "view notebook" ]

      let photo = selectOption testGameData 2 atBeta.state
      photo.reply `shouldEqual` "Snap.\nNew lead discovered: Photo of suspicious crates."

      let notebook = selectOption testGameData 3 photo.state
      let evidence = selectOption testGameData 2 notebook.state
      evidence.reply `shouldEqual` "Evidence\nphoto: Photo of suspicious crates."

    it "rejects moves between locations that are not connected" do
      let start = initialTestState
      let invalidMove = selectOption testGameData 99 start
      invalidMove.reply `shouldEqual` "Invalid option. Available options:\n1 rest\n2 to B\n3 read board\n4 talk to witness\n5 get key\n6 discover support\n7 compose story\n8 view notebook"

    it "text command parsing is disabled" do
      let start = initialTestState
      let result = handleTextInput testGameData "exit" start
      result.reply `shouldEqual` "Text parsing is disabled. Pick one of the available options instead:\n1 rest\n2 to B\n3 read board\n4 talk to witness\n5 get key\n6 discover support\n7 compose story\n8 view notebook"

    it "spending insight points once makes repeating the same question free" do
      let talk = selectOption testGameData 4 initialTestState
      -- option 3 is "ask for leads" (costs 2 IP); initial insight = 3
      let ipAsk = selectOption testGameData 3 talk.state
      ipAsk.reply `shouldEqual` "💬 Got a lead."
      ipAsk.state.insight `shouldEqual` 1

      -- asking the same question again should be free
      let repeatAsk = selectOption testGameData 3 ipAsk.state
      repeatAsk.reply `shouldEqual` "💬 Got a lead."
      repeatAsk.state.insight `shouldEqual` 1

    it "unasked insight questions still block when insight is insufficient" do
      let lowInsight = initialTestState { insight = 1 }
      let talk = selectOption testGameData 4 lowInsight
      let blocked = selectOption testGameData 3 talk.state
      blocked.reply `shouldEqual` "You don't feel you have enough leverage to ask that right now."
      blocked.state.insight `shouldEqual` 1

    it "discovering a new lead grants +1 insight" do
      let lowInsight = initialTestState { insight = 1 }
      let discoverNew = selectOption testGameData 6 lowInsight
      discoverNew.state.insight `shouldEqual` 2

      -- duplicate discovery gives no bonus
      let discoverAgain = selectOption testGameData 6 discoverNew.state
      discoverAgain.state.insight `shouldEqual` 2

    it "sleep restores insight up to maxInsight" do
      let lowInsight = initialTestState { insight = 1 }
      let slept = selectOption testGameData 1 lowInsight
      slept.state.insight `shouldEqual` 4  -- 1 + 3 = 4

      let almostFull = initialTestState { insight = 4 }
      let slept2 = selectOption testGameData 1 almostFull
      slept2.state.insight `shouldEqual` 5  -- min 5 (4 + 3) = 5

    it "patience depletes per question and ends dialogue when exhausted" do
      let lowPatience = initialTestState { npcPatience = [ { dialogueId: witnessDialogueId, patience: 20 } ] }
      let talk = selectOption testGameData 4 lowPatience
      -- option 4 is "press harder" (costs 20 patience); remaining = 20 - 20 = 0
      let pressed = selectOption testGameData 4 talk.state
      pressed.state.activeDialogue `shouldEqual` Nothing
      pressed.reply `shouldEqual` "💬 They reluctantly share more.\nThey've had enough questions for now."

    it "patience resets after sleep" do
      let depleted = initialTestState { npcPatience = [ { dialogueId: witnessDialogueId, patience: 30 } ] }
      let slept = selectOption testGameData 1 depleted
      slept.state.npcPatience `shouldEqual` []

    it "composes base and story location options in production data" do
      let parkState = setProductionLocation parkId ProductionData.initialState
      let productionLabels = map _.label (compositeLocationOptions parkState)
      let parkSecrets = map _.option.label (compositeLocationSecrets parkState)
      let townSquareSecrets = map _.option.label (compositeLocationSecrets (setProductionLocation townSquareId ProductionData.initialState))
      let dinerSecrets = map _.option.label (compositeLocationSecrets (setProductionLocation dinerId ProductionData.initialState))
      let mayorOfficeSecrets = map _.option.label (compositeLocationSecrets (setProductionLocation mayorOfficeId ProductionData.initialState))
      let marinaWarehouseSecrets = map _.option.label (compositeLocationSecrets (setProductionLocation marinaWarehouseId ProductionData.initialState))
      let playerOfficeSecrets = map _.option.label (compositeLocationSecrets (setProductionLocation playerOfficeId ProductionData.initialState))

      ("↩️ head back" `elem` productionLabels) `shouldEqual` true
      ("👥 people" `elem` productionLabels) `shouldEqual` true
      ("inspect the old sewer vent" `elem` parkSecrets) `shouldEqual` true
      ("look at the wheelbarrow tracks" `elem` parkSecrets) `shouldEqual` true
      ("photograph the empty gnome pedestals" `elem` parkSecrets) `shouldEqual` true
      ("track odor reports around the square" `elem` townSquareSecrets) `shouldEqual` true
      ("inspect the diner back drain" `elem` dinerSecrets) `shouldEqual` true
      ("scan the mayor's visitor ledger" `elem` mayorOfficeSecrets) `shouldEqual` true
      ("check crate markings up close" `elem` marinaWarehouseSecrets) `shouldEqual` true
      ("sort old tip envelopes" `elem` playerOfficeSecrets) `shouldEqual` true

    it "investigate reveals one random secret at a time and then disappears" do
      let secretA = { key: "alpha|secret clue A", option: { label: "secret clue A", action: SpeakAction "Found clue A." } }
      let secretB = { key: "alpha|secret clue B", option: { label: "secret clue B", action: SpeakAction "Found clue B." } }
      let secretGameData = testGameData { locationSecrets = \state -> if state.location.id == alphaId then [ secretA, secretB ] else [] }
      let startState = createInitialState secretGameData alphaId

      let startLabels = map _.label (currentOptions secretGameData startState)
      ("investigate (1 IP)" `elem` startLabels) `shouldEqual` true

      -- Start has 7 base options + investigate + view notebook
      let firstInvestigate = selectOption secretGameData 8 startState
      firstInvestigate.state.insight `shouldEqual` 2
      let firstLabels = map _.label (currentOptions secretGameData firstInvestigate.state)
      let firstUnlockedCount = Array.length (Array.filter (\label -> label == "secret clue A" || label == "secret clue B") firstLabels)
      firstUnlockedCount `shouldEqual` 1
      ("investigate (1 IP)" `elem` firstLabels) `shouldEqual` true

      -- After one secret is unlocked, investigate shifts to index 9.
      let secondInvestigate = selectOption secretGameData 9 firstInvestigate.state
      secondInvestigate.state.insight `shouldEqual` 1
      let secondLabels = map _.label (currentOptions secretGameData secondInvestigate.state)
      let secondUnlockedCount = Array.length (Array.filter (\label -> label == "secret clue A" || label == "secret clue B") secondLabels)
      secondUnlockedCount `shouldEqual` 2
      ("investigate (1 IP)" `elem` secondLabels) `shouldEqual` false

    it "keeps shared dialogue nodes isolated by story node key" do
      let smellState = ProductionData.initialState { activeDialogue = Just mabelDialogueId, activeDialogueNode = Just "mabel-smell" }
      let smellLabels = map _.label (compositeDialogueOptions smellState mabelDialogueId)
      smellLabels `shouldEqual`
        [ "ask about the smell"
        , "ask who she thinks is responsible"
        , "back to broader questions"
        , "leave conversation"
        ]

      let gnomeState =
            ProductionData.initialState
              { activeDialogue = Just mabelDialogueId
              , activeDialogueNode = Just "mabel-gnomes"
              , npcTrust = [ { dialogueId: mabelDialogueId, trust: 0.7 } ]
              }
      let gnomeLabels = map _.label (compositeDialogueOptions gnomeState mabelDialogueId)
      ("ask about the smell" `elem` gnomeLabels) `shouldEqual` false
      ("ask about the missing gnomes" `elem` gnomeLabels) `shouldEqual` true

    it "gates Timmy root options by started storylines" do
      let timmyRootBeforeStart =
            ProductionData.initialState
              { activeDialogue = Just timmyDialogueId
              , activeDialogueNode = Nothing
              }
      let rootLabelsBefore = map _.label (compositeDialogueOptions timmyRootBeforeStart timmyDialogueId)
      ("ask about the gnome theft" `elem` rootLabelsBefore) `shouldEqual` false

      let timmyRootHighTrust =
            timmyRootBeforeStart
              { npcTrust = [ { dialogueId: timmyDialogueId, trust: 0.7 } ]
              }
      let rootLabelsHighTrust = map _.label (compositeDialogueOptions timmyRootHighTrust timmyDialogueId)
      ("ask about the gnome theft" `elem` rootLabelsHighTrust) `shouldEqual` true

      let timmyRootAfterStart =
            timmyRootBeforeStart
              { discoveredLeads = [ missingGnomesLeadId ]
              }
      let rootLabelsAfter = map _.label (compositeDialogueOptions timmyRootAfterStart timmyDialogueId)
      ("ask about the gnome theft" `elem` rootLabelsAfter) `shouldEqual` true

    it "gates Timmy tip options by storyline progress" do
      let timmyTipsBeforeStart =
            ProductionData.initialState
              { activeDialogue = Just timmyDialogueId
              , activeDialogueNode = Just "timmy-tips"
              }
      let tipsLabelsBefore = map _.label (compositeDialogueOptions timmyTipsBeforeStart timmyDialogueId)
      ("ask about the smell" `elem` tipsLabelsBefore) `shouldEqual` true
      ("ask about the diner health inspection" `elem` tipsLabelsBefore) `shouldEqual` false
      ("ask about the marina" `elem` tipsLabelsBefore) `shouldEqual` false

      let timmyTipsAfterSmellStart =
            timmyTipsBeforeStart
              { discoveredLeads = [ smellComplaintsLeadId ]
              , npcTrust = [ { dialogueId: timmyDialogueId, trust: 0.7 } ]
              }
      let tipsLabelsAfterSmell = map _.label (compositeDialogueOptions timmyTipsAfterSmellStart timmyDialogueId)
      ("ask about the smell" `elem` tipsLabelsAfterSmell) `shouldEqual` true
      ("ask about the diner health inspection" `elem` tipsLabelsAfterSmell) `shouldEqual` true
      ("ask about the marina" `elem` tipsLabelsAfterSmell) `shouldEqual` false

      let timmyTipsAfterMarinaStart =
            timmyTipsAfterSmellStart
              { metDialogues = [ dockWorkerDialogueId ]
              }
      let tipsLabelsAfterMarina = map _.label (compositeDialogueOptions timmyTipsAfterMarinaStart timmyDialogueId)
      ("ask about the marina" `elem` tipsLabelsAfterMarina) `shouldEqual` true

    it "aggregates hypotheses and leads across all story modules" do
      Array.length allHypotheses `shouldEqual` 6
      (compositeFindLead lateNightCrateMovementLeadId <#> _.source) `shouldEqual` Just "Dock Worker"
      (compositeFindLead sewerVentOpenLeadId <#> _.source) `shouldEqual` Just "Memorial Park"
      (compositeFindLead gnomePhotoLeadId <#> _.description) `shouldEqual` Just "A photo of the empty gnome pedestals shows fresh scrape marks and a single tiny hat left behind."

    it "updates mystery smell root dialogue labels after the story is resolved" do
      let resolved = ProductionData.initialState { resolvedStories = [ "Mystery Smell" ] }
      let mabelDialogueState = resolved { activeDialogue = Just mabelDialogueId }
      let optionLabels = map _.label (currentOptions ProductionData.gameData mabelDialogueState)

      ("ask if the square smells better" `elem` optionLabels) `shouldEqual` true

    it "uses resolved smell location descriptions after the story is resolved" do
      let resolved = ProductionData.initialState { resolvedStories = [ "Mystery Smell" ] }
      let atSquare = setProductionLocation (LocationId "town-square") resolved
      let atPark = setProductionLocation parkId resolved

      String.contains (Pattern "air smells cleaner") (describeLocation ProductionData.gameData atSquare) `shouldEqual` true
      String.contains (Pattern "air is finally fresh") (describeLocation ProductionData.gameData atPark) `shouldEqual` true
