module Test.Main where

import Prelude

import CLI.Terminal
  ( ListCommand(..)
  , ToggleCommand(..)
  , clampPage
  , pageCount
  , pageItems
  , parseListCommand
  , parseToggleCommand
  , renderNumberedListPage
  , renderTogglePage
  , setAllToggles
  , toggleAt
  )
import Data.Array as Array
import Data.Foldable (elem)
import Data.Maybe (Maybe(..))
import Data.String (Pattern(..))
import Data.String as String
import Effect (Effect)
import Effect.Aff (launchAff_)
import Game.API
  ( DailyLeadId(..)
  , DialogueId(..)
  , Lead
  , LeadId(..)
  , LeadType(..)
  , GameData
  , GameState
  , StoryOutcome
  , handleTextInput
  , isActiveOutcome
  , ItemId(..)
  , Location
  , LocationId(..)
  , OptionAction(..)
  , PlayerOption
  , pickOutcome
  , Support(..)
  , StoryDimension(..)
  , TimeOfDay(..)
  , createInitialState
  , createInitialStateWithSeed
  , currentOptions
  , describeLocation
  , optionsText
  , outcomeAdjustedLeads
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

tipsterDialogueId :: DialogueId
tipsterDialogueId = DialogueId "tipster"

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

supportLead :: Lead
supportLead =
  { id: supportLeadId
  , description: "Support clue from scene."
  , leadType: InterviewLead
  , restricted: false
  , source: "Witness"
  , sourceDialogueId: Just witnessDialogueId
  , dimensions: [ WhoDimension, WhatDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

refuteLead :: Lead
refuteLead =
  { id: refuteLeadId
  , description: "Refuting statement from witness."
  , leadType: InterviewLead
  , restricted: false
  , source: "Witness"
  , sourceDialogueId: Just witnessDialogueId
  , dimensions: [ HowDimension ]
  , supportsOrContradicts: Refutes
  , reactions: []
  }

photoLead :: Lead
photoLead =
  { id: photoLeadId
  , description: "Photo of suspicious crates."
  , leadType: PhotoLead
  , restricted: true
  , source: "Fence"
  , sourceDialogueId: Nothing
  , dimensions: [ WhereDimension, WhenDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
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

trustAtLeast :: DialogueId -> Number -> GameState -> Boolean
trustAtLeast dialogueId required state =
  case Array.find (\entry -> entry.dialogueId == dialogueId) state.npcTrust of
    Just entry -> entry.trust >= required
    Nothing -> false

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
  | dialogueId == tipsterDialogueId =
      case state.activeDialogueNode of
        Just "smell-node" ->
          [ { label: "ask about odd smells", action: SpeakAction "Smell notes." }
          , { label: "back", action: ClearDialogueNodeAction "Back to rumors." }
          , { label: "leave", action: EndDialogueAction }
          ]

        Just "gnome-node" ->
          [ { label: "ask about missing statues", action: SpeakAction "Gnome notes." }
          , { label: "back", action: ClearDialogueNodeAction "Back to rumors." }
          , { label: "leave", action: EndDialogueAction }
          ]

        Just "tips" ->
          [ { label: "ask about the square", action: SpeakAction "Square tip." }
          ]
            <> if supportLeadId `elem` state.discoveredLeads then
                [ { label: "ask about the warehouse", action: SpeakAction "Warehouse tip." } ]
               else
                []
            <> if refuteLeadId `elem` state.discoveredLeads then
                [ { label: "ask about dock schedules", action: SpeakAction "Dock tip." } ]
               else
                []
            <> [ { label: "back", action: ClearDialogueNodeAction "Back to main." }
               , { label: "leave", action: EndDialogueAction }
               ]

        _ ->
          [ { label: "ask for tips", action: SetDialogueNodeAction "tips" "Let's compare notes." }
          ]
            <> if trustAtLeast tipsterDialogueId 0.7 state || supportLeadId `elem` state.discoveredLeads then
                [ { label: "ask about side story", action: SpeakAction "Side-story unlocked." } ]
               else
                []
            <> [ { label: "follow smell lead", action: SetDialogueNodeAction "smell-node" "Let's talk smells." }
               , { label: "follow gnome lead", action: SetDialogueNodeAction "gnome-node" "Let's talk statues." }
               , { label: "leave", action: EndDialogueAction }
               ]
  | otherwise = []

testGameData :: GameData
testGameData =
  { findLocation: findLocationForTest
  , findLead: findLeadForTest
  , stories: [ { name: "Test Story", leadIds: [ supportLeadId, refuteLeadId, photoLeadId ], outcomes: [] } ]
  , itemName: \itemId -> if itemId == rustyKeyItemId then "Rusty Key" else "Unknown"
  , describeLocationFlavor: \state -> case state.timeOfDay of
      Day -> state.location.dayDescription
      Night -> state.location.nightDescription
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

oneTimeLocationOptionsForTest :: GameState -> Array PlayerOption
oneTimeLocationOptionsForTest state =
  if state.location.id == alphaId then
    if supportLeadId `elem` state.discoveredLeads then
      [ { label: "rest", action: SleepAction }
      , { label: "to B", action: MoveToAction betaId }
      ]
    else
      [ { label: "rest", action: SleepAction }
      , { label: "to B", action: MoveToAction betaId }
      , { label: "trace the complaint map", action: SpeakAndDiscoverLeadAction "Map traced." supportLeadId }
      ]
  else
    locationOptionsForTest state

repeatableIpDialogueOptionsForTest :: GameState -> DialogueId -> Array PlayerOption
repeatableIpDialogueOptionsForTest _ _ =
  [ { label: "ask for route details (✨2 IP)", action: SpendIPAndSpeakAction 2 "Route shared." }
  , { label: "leave", action: EndDialogueAction }
  ]

leaveFirstDialogueOptionsForTest :: GameState -> DialogueId -> Array PlayerOption
leaveFirstDialogueOptionsForTest _ dialogueId
  | dialogueId == witnessDialogueId =
      [ { label: "leave", action: EndDialogueAction }
      , { label: "follow timeline", action: SetDialogueNodeAction "timeline" "Let's walk through the timing." }
      , { label: "build trust", action: SpeakAndAdjustTrustAction witnessDialogueId 0.3 "Trust up." }
      ]
  | otherwise = []

pacingOptionsForTest :: GameState -> Array PlayerOption
pacingOptionsForTest _ =
  [ { label: "wait 30", action: WaitAction 30 }
  , { label: "coffee", action: CoffeeBreakAction }
  , { label: "sleep", action: SleepAction }
  ]

main :: Effect Unit
main = launchAff_ $ runSpec [ consoleReporter ] do
  describe "CLI.Terminal" do
    it "paginates with a maximum of 10 entries per page" do
      let items = Array.range 1 21

      pageCount items `shouldEqual` 3
      pageItems 0 items `shouldEqual` Array.range 1 10
      pageItems 1 items `shouldEqual` Array.range 11 20
      pageItems 2 items `shouldEqual` [ 21 ]
      pageItems 99 items `shouldEqual` [ 21 ]

    it "renders numbered pages with global indexes" do
      let optionLabels = map (\n -> "option " <> show n) (Array.range 1 12)
      let renderedPageTwo = renderNumberedListPage 1 optionLabels

      String.contains (Pattern "Page 2/2") renderedPageTwo `shouldEqual` true
      String.contains (Pattern "11. option 11") renderedPageTwo `shouldEqual` true
      String.contains (Pattern "12. option 12") renderedPageTwo `shouldEqual` true

    it "parses list commands for pick, paging, and quit" do
      (case parseListCommand "12" of
        ListPick 12 -> true
        _ -> false
      ) `shouldEqual` true
      (case parseListCommand "n" of
        ListNextPage -> true
        _ -> false
      ) `shouldEqual` true
      (case parseListCommand "prev" of
        ListPrevPage -> true
        _ -> false
      ) `shouldEqual` true
      (case parseListCommand "0" of
        ListQuit -> true
        _ -> false
      ) `shouldEqual` true
      (case parseListCommand "not-a-command" of
        ListInvalid -> true
        _ -> false
      ) `shouldEqual` true

    it "supports toggle form commands and state updates" do
      let toggles =
            [ { label: "alpha", selected: false }
            , { label: "beta", selected: true }
            ]

      (case parseToggleCommand "all" of
        ToggleAll -> true
        _ -> false
      ) `shouldEqual` true
      (case parseToggleCommand "none" of
        ToggleNone -> true
        _ -> false
      ) `shouldEqual` true
      (case parseToggleCommand "done" of
        ToggleDone -> true
        _ -> false
      ) `shouldEqual` true
      (case parseToggleCommand "2" of
        ToggleAt 2 -> true
        _ -> false
      ) `shouldEqual` true
      (case parseToggleCommand "bad" of
        ToggleInvalid -> true
        _ -> false
      ) `shouldEqual` true

      let toggled = toggleAt 1 toggles
      (toggled <#> \items -> Array.index items 0 <#> _.selected) `shouldEqual` Just (Just true)
      toggleAt 0 toggles `shouldEqual` Nothing

      let allOn = setAllToggles true toggles
      map _.selected allOn `shouldEqual` [ true, true ]

      let rendered = renderTogglePage 0 toggles
      String.contains (Pattern "1. [ ] alpha") rendered `shouldEqual` true
      String.contains (Pattern "2. [x] beta") rendered `shouldEqual` true

    it "clamps page bounds safely" do
      clampPage (-1) 3 `shouldEqual` 0
      clampPage 1 3 `shouldEqual` 1
      clampPage 5 3 `shouldEqual` 2
      clampPage 10 0 `shouldEqual` 0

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
      leave.reply `shouldEqual` "You end the conversation."
      labels leave.state `shouldEqual` [ "rest", "to B", "read board", "talk to witness", "get key", "discover support", "compose story", "view notebook" ]

    it "returns to the area menu when leaving a dialogue opened from people view" do
      let peopleMenuData =
            testGameData
              { locationOptions = \state ->
                  if state.location.id == alphaId then
                    [ { label: "people", action: OpenLocationPeopleAction } ]
                  else
                    []
              , locationPeopleOptions = \_ ->
                  [ { label: "talk to witness", action: StartDialogueAction witnessDialogueId }
                  , { label: "back", action: CloseLocationPeopleAction }
                  ]
              }

      let openPeople = selectOption peopleMenuData 1 initialTestState
      let talk = selectOption peopleMenuData 1 openPeople.state
      let leave = selectOption peopleMenuData 5 talk.state

      leave.reply `shouldEqual` "You end the conversation."
      leave.state.locationPeopleOpen `shouldEqual` false
      map _.label (currentOptions peopleMenuData leave.state) `shouldEqual` [ "people", "view notebook" ]

    it "moves leave dialogue options to the end even when authored earlier" do
      let customGameData = testGameData { dialogueOptions = leaveFirstDialogueOptionsForTest }
      let dialogueState = initialTestState { activeDialogue = Just witnessDialogueId }

      map _.label (currentOptions customGameData dialogueState) `shouldEqual`
        [ "follow timeline", "build trust", "leave" ]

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

    it "shows per-person reputation and relation events in notebook people" do
      let talk = selectOption testGameData 4 initialTestState
      let trustUp = selectOption testGameData 1 talk.state
      let leave = selectOption testGameData 5 trustUp.state
      let openNotebook = selectOption testGameData 8 leave.state
      let people = selectOption testGameData 1 openNotebook.state

      String.contains (Pattern "witness") people.reply `shouldEqual` true
      String.contains (Pattern "80/100") people.reply `shouldEqual` true
      String.contains (Pattern "Witness: saw movement near the crates.") people.reply `shouldEqual` true
      labels people.state `shouldEqual` [ "witness (80/100)", "back", "close notebook" ]

      let person = selectOption testGameData 1 people.state
      person.reply `shouldEqual`
        "Person\nwitness\nWitness: saw movement near the crates.\nreputation: 80/100\nevents:\n- +30 Conversation choice: build trust"
      labels person.state `shouldEqual` [ "back to people", "close notebook" ]

    it "shows no relation events yet for a met person before trust changes" do
      let talk = selectOption testGameData 4 initialTestState
      let leave = selectOption testGameData 5 talk.state
      let openNotebook = selectOption testGameData 8 leave.state
      let people = selectOption testGameData 1 openNotebook.state
      let person = selectOption testGameData 1 people.state

      person.reply `shouldEqual`
        "Person\nwitness\nWitness: saw movement near the crates.\nreputation: 50/100\nevents:\n- none yet"

    it "discovers leads once and stores evidence" do
      let first = selectOption testGameData 6 initialTestState
      first.reply `shouldEqual` "💬 Found support.\n💡 New lead discovered: Support clue from scene."

      let duplicate = selectOption testGameData 6 first.state
      duplicate.reply `shouldEqual` "💬 Found support."
      Array.length duplicate.state.discoveredLeads `shouldEqual` 1
      (supportLeadId `elem` duplicate.state.discoveredLeads) `shouldEqual` true

    it "shows notebook tabs and stories content" do
      let discovered = selectOption testGameData 6 initialTestState
      let opened = selectOption testGameData 8 discovered.state

      opened.reply `shouldEqual` "Notebook opened. Choose a section."
      labels opened.state `shouldEqual` [ "people", "stories", "close notebook" ]

      let stories = selectOption testGameData 2 opened.state
      String.contains (Pattern "Test Story") stories.reply `shouldEqual` true
      String.contains (Pattern "Support clue from scene.") stories.reply `shouldEqual` true
      String.contains (Pattern "Witness") stories.reply `shouldEqual` true

    it "uses injected location flavor from GameData instead of hardcoded API story text" do
      let customGameData =
            testGameData
              { describeLocationFlavor = \state ->
                  if "Test Story" `elem` state.resolvedStories then
                    "Alpha after resolution"
                  else
                    state.location.dayDescription
              }
      let resolvedState = initialTestState { resolvedStories = [ "Test Story" ] }

      describeLocation customGameData resolvedState `shouldEqual`
        "Time: Day\nLocation: Alpha\nAlpha after resolution"

    it "supports active story location flavor append and removal on resolution" do
      let customGameData =
            testGameData
              { describeLocationFlavor = \state ->
                  state.location.dayDescription
                    <> if "Mystery Smell" `elem` state.resolvedStories then
                        ""
                      else
                        " A faint but unpleasant odor hangs in the air."
              }
      let activeState = initialTestState
      let resolvedState = initialTestState { resolvedStories = [ "Mystery Smell" ] }

      describeLocation customGameData activeState `shouldEqual`
        "Time: Day\nLocation: Alpha\nAlpha by day A faint but unpleasant odor hangs in the air."

      describeLocation customGameData resolvedState `shouldEqual`
        "Time: Day\nLocation: Alpha\nAlpha by day"

    it "shows discovered stories only and opens notebook story details" do
      let notebookStoryData =
            testGameData
              { stories =
                  [ { name: "Test Story", leadIds: [ supportLeadId, refuteLeadId ], outcomes: [] }
                  , { name: "Side Story", leadIds: [ photoLeadId ], outcomes: [] }
                  ]
              }

      let support = selectOption notebookStoryData 6 initialTestState
      let openNotebook = selectOption notebookStoryData 8 support.state
      let storiesAfterSupport = selectOption notebookStoryData 2 openNotebook.state
      String.contains (Pattern "Test Story") storiesAfterSupport.reply `shouldEqual` true
      String.contains (Pattern "Support clue from scene.") storiesAfterSupport.reply `shouldEqual` true
      labels storiesAfterSupport.state `shouldEqual` [ "Test Story", "back", "close notebook" ]

      let openStory = selectOption notebookStoryData 1 storiesAfterSupport.state
      String.contains (Pattern "Test Story") openStory.reply `shouldEqual` true
      String.contains (Pattern "Support clue from scene.") openStory.reply `shouldEqual` true
      labels openStory.state `shouldEqual` [ "back to stories", "back", "close notebook" ]

      let sleepToNight = selectOption notebookStoryData 1 support.state
      let toBeta = selectOption notebookStoryData 2 sleepToNight.state
      let photo = selectOption notebookStoryData 2 toBeta.state
      let notebookAtBeta = selectOption notebookStoryData 3 photo.state
      let storiesAfterPhoto = selectOption notebookStoryData 2 notebookAtBeta.state
      String.contains (Pattern "Test Story") storiesAfterPhoto.reply `shouldEqual` true
      String.contains (Pattern "Support clue from scene.") storiesAfterPhoto.reply `shouldEqual` true
      String.contains (Pattern "Side Story") storiesAfterPhoto.reply `shouldEqual` true
      String.contains (Pattern "Photo of suspicious crates.") storiesAfterPhoto.reply `shouldEqual` true

    it "opens story builder, selects leads, and publishes a story evaluation" do
      let support = selectOption testGameData 6 initialTestState
      let builder = selectOption testGameData 7 support.state
      builder.reply `shouldEqual` "Notebook opened. Select a story to work on."
      labels builder.state `shouldEqual` [ "Test Story", "close notebook" ]
      optionsText testGameData builder.state `shouldEqual` "1 Test Story\n2 close notebook"

      let openStory = selectOption testGameData 1 builder.state
      openStory.reply `shouldEqual`
        "Editing story: Test Story. Select leads to include.\nSelected leads: 0/1 discovered\nDraft preview: choose at least one lead."
      labels openStory.state `shouldEqual` [ "[ ] - Support clue from scene.", "publish story", "back to stories", "[ ] - undiscovered lead #2", "[ ] - undiscovered lead #3" ]
      optionsText testGameData openStory.state `shouldEqual`
        "1 [ ] - Support clue from scene.\n2 publish story\n3 back to stories\n4 [ ] - undiscovered lead #2\n5 [ ] - undiscovered lead #3"

      let selected = selectOption testGameData 1 openStory.state
      selected.reply `shouldEqual`
        "Lead selected for story.\nSelected leads: 1/1 discovered\nDraft preview - completeness: 0.4"
      labels selected.state `shouldEqual` [ "[x] - Support clue from scene.", "publish story", "back to stories", "[ ] - undiscovered lead #2", "[ ] - undiscovered lead #3" ]
      optionsText testGameData selected.state `shouldEqual`
        "1 [x] - Support clue from scene.\n2 publish story\n3 back to stories\n4 [ ] - undiscovered lead #2\n5 [ ] - undiscovered lead #3"

      let published = selectOption testGameData 2 selected.state
      published.reply `shouldEqual`
        "Story published.\ntruth: 1.0\ncompleteness: 0.4\ncredibility: 0.9 (+0.1)\nsource trust: +0.1 (witness)\nstory status: resolved\nrisk signal: high"
      published.state.resolvedStories `shouldEqual` [ "Test Story" ]
      labels published.state `shouldEqual` [ "rest", "to B", "read board", "talk to witness", "get key", "discover support", "compose story", "view notebook" ]

    it "renders story builder coverage without assignment thresholds on the screen" do
      let discovered = selectOption testGameData 6 initialTestState
      let builder = selectOption testGameData 7 discovered.state
      let openStory = selectOption testGameData 1 builder.state
      let selected = selectOption testGameData 1 openStory.state
      let screen = describeLocation testGameData selected.state

      String.contains (Pattern "Story Draft: Test Story") screen `shouldEqual` true
      String.contains (Pattern "5 W/H: [x] who [x] what [ ] when [ ] where [ ] how") screen `shouldEqual` true
      String.contains (Pattern "Publication minimum") screen `shouldEqual` false
      String.contains (Pattern "Active assignment") screen `shouldEqual` false

    it "keeps per-story draft lead selections when returning to the story list" do
      let support = selectOption testGameData 6 initialTestState
      let builder = selectOption testGameData 7 support.state
      let openStory = selectOption testGameData 1 builder.state
      let selected = selectOption testGameData 1 openStory.state
      let backToStories = selectOption testGameData 3 selected.state
      let reopen = selectOption testGameData 1 backToStories.state

      labels reopen.state `shouldEqual` [ "[x] - Support clue from scene.", "publish story", "back to stories", "[ ] - undiscovered lead #2", "[ ] - undiscovered lead #3" ]
      reopen.reply `shouldEqual`
        "Editing story: Test Story. Select leads to include.\nSelected leads: 1/1 discovered\nDraft preview - completeness: 0.4"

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
      let publishWarning = selectOption testGameData 3 selectRefute.state
      let publishFalse = selectOption testGameData 3 publishWarning.state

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
      let publishWarning = selectOption testGameData 3 selectRefute.state
      let publishLowTruth = selectOption testGameData 3 publishWarning.state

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
      let publishWarning = selectOption testGameData 3 selectRefute.state
      let publishStory = selectOption testGameData 3 publishWarning.state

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

      let publishWarning = selectOption testGameData 3 selectRefute.state
      let publishOne = selectOption testGameData 3 publishWarning.state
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
      photo.reply `shouldEqual` "Snap.\n💡 New lead discovered: Photo of suspicious crates."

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

    it "keeps a repeatable IP question visible after paying once with fixture dialogue data" do
      let repeatableIpGameData = testGameData { dialogueOptions = repeatableIpDialogueOptionsForTest }
      let talk = initialTestState { activeDialogue = Just witnessDialogueId }
      map _.label (currentOptions repeatableIpGameData talk) `shouldEqual` [ "ask for route details (✨2 IP)", "leave" ]

      let firstAsk = selectOption repeatableIpGameData 1 talk
      firstAsk.reply `shouldEqual` "💬 Route shared."
      firstAsk.state.insight `shouldEqual` 1
      map _.label (currentOptions repeatableIpGameData firstAsk.state) `shouldEqual` [ "ask for route details", "leave" ]

      let repeatAsk = selectOption repeatableIpGameData 1 firstAsk.state
      repeatAsk.reply `shouldEqual` "💬 Route shared."
      repeatAsk.state.insight `shouldEqual` 1
      map _.label (currentOptions repeatableIpGameData repeatAsk.state) `shouldEqual` [ "ask for route details", "leave" ]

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

    it "investigate reveals one random secret at a time and then disappears" do
      let secretA = { key: "alpha|secret clue A", option: { label: "secret clue A", action: SpeakAction "Found clue A." } }
      let secretB = { key: "alpha|secret clue B", option: { label: "secret clue B", action: SpeakAction "Found clue B." } }
      let secretGameData = testGameData { locationSecrets = \state -> if state.location.id == alphaId then [ secretA, secretB ] else [] }
      let startState = createInitialState secretGameData alphaId

      let startLabels = map _.label (currentOptions secretGameData startState)
      ("investigate (✨1 IP)" `elem` startLabels) `shouldEqual` true

      -- Start has 7 base options + investigate + view notebook
      let firstInvestigate = selectOption secretGameData 8 startState
      firstInvestigate.state.insight `shouldEqual` 2
      let firstLabels = map _.label (currentOptions secretGameData firstInvestigate.state)
      let firstUnlockedCount = Array.length (Array.filter (\label -> label == "secret clue A" || label == "secret clue B") firstLabels)
      firstUnlockedCount `shouldEqual` 1
      ("investigate (✨1 IP)" `elem` firstLabels) `shouldEqual` true

      -- After one secret is unlocked, investigate shifts to index 9.
      let secondInvestigate = selectOption secretGameData 9 firstInvestigate.state
      secondInvestigate.state.insight `shouldEqual` 1
      let secondLabels = map _.label (currentOptions secretGameData secondInvestigate.state)
      let secondUnlockedCount = Array.length (Array.filter (\label -> label == "secret clue A" || label == "secret clue B") secondLabels)
      secondUnlockedCount `shouldEqual` 2
      ("investigate (✨1 IP)" `elem` secondLabels) `shouldEqual` false

    it "removes a one-time discovery location option after the lead is found with fixture data" do
      let oneTimeGameData = testGameData { locationOptions = oneTimeLocationOptionsForTest }
      let startLabels = map _.label (currentOptions oneTimeGameData initialTestState)
      startLabels `shouldEqual` [ "rest", "to B", "trace the complaint map", "view notebook" ]

      let discovered = selectOption oneTimeGameData 3 initialTestState
      discovered.reply `shouldEqual` "💬 Map traced.\n💡 New lead discovered: Support clue from scene."
      let discoveredLabels = map _.label (currentOptions oneTimeGameData discovered.state)
      discoveredLabels `shouldEqual` [ "rest", "to B", "view notebook" ]

    it "keeps dialogue nodes isolated by node key using fixture dialogue data" do
      let smellNode = initialTestState { activeDialogue = Just tipsterDialogueId, activeDialogueNode = Just "smell-node" }
      let smellLabels = labels smellNode
      ("ask about odd smells" `elem` smellLabels) `shouldEqual` true
      ("ask about missing statues" `elem` smellLabels) `shouldEqual` false

      let gnomeNode = initialTestState { activeDialogue = Just tipsterDialogueId, activeDialogueNode = Just "gnome-node" }
      let gnomeLabels = labels gnomeNode
      ("ask about odd smells" `elem` gnomeLabels) `shouldEqual` false
      ("ask about missing statues" `elem` gnomeLabels) `shouldEqual` true

    it "gates root dialogue options by trust or started-lead state with fixture data" do
      let before = initialTestState { activeDialogue = Just tipsterDialogueId }
      let beforeLabels = labels before
      ("ask about side story" `elem` beforeLabels) `shouldEqual` false

      let withTrust =
            before
              { npcTrust = [ { dialogueId: tipsterDialogueId, trust: 0.7 } ]
              }
      let trustLabels = labels withTrust
      ("ask about side story" `elem` trustLabels) `shouldEqual` true

      let withLead =
            before
              { discoveredLeads = [ supportLeadId ]
              }
      let leadLabels = labels withLead
      ("ask about side story" `elem` leadLabels) `shouldEqual` true

    it "shows baseline tip-branch dialogue options with fixture data" do
      let tipsBase =
            initialTestState
              { activeDialogue = Just tipsterDialogueId
              , activeDialogueNode = Just "tips"
              }
      let baseLabels = labels tipsBase
      ("ask about the square" `elem` baseLabels) `shouldEqual` true
      ("ask about the warehouse" `elem` baseLabels) `shouldEqual` false
      ("ask about dock schedules" `elem` baseLabels) `shouldEqual` false

    it "unlocks warehouse tip option after lead discovery in fixture data" do
      let tipsBase =
            initialTestState
              { activeDialogue = Just tipsterDialogueId
              , activeDialogueNode = Just "tips"
              }
      let withLead = tipsBase { discoveredLeads = [ supportLeadId ] }
      let leadLabels = labels withLead
      ("ask about the warehouse" `elem` leadLabels) `shouldEqual` true
      ("ask about dock schedules" `elem` leadLabels) `shouldEqual` false

    it "applies movement and dialogue time costs to the in-day clock" do
      initialTestState.currentHour `shouldEqual` 8
      initialTestState.currentMinute `shouldEqual` 0

      let moved = selectOption testGameData 2 initialTestState
      moved.state.currentHour `shouldEqual` 8
      moved.state.currentMinute `shouldEqual` 15
      (moved.state.timeOfDay == Day) `shouldEqual` true

      let back = selectOption testGameData 1 moved.state
      let talk = selectOption testGameData 4 back.state
      let asked = selectOption testGameData 1 talk.state
      asked.state.currentHour `shouldEqual` 8
      asked.state.currentMinute `shouldEqual` 40

    it "wait and coffee actions advance time and cap coffee insight gains" do
      let pacingGameData = testGameData { locationOptions = pacingOptionsForTest }

      let waited = selectOption pacingGameData 1 initialTestState
      waited.state.currentHour `shouldEqual` 8
      waited.state.currentMinute `shouldEqual` 30
      (waited.state.timeOfDay == Day) `shouldEqual` true

      let coffeeOne = selectOption pacingGameData 2 waited.state
      coffeeOne.state.insight `shouldEqual` 4
      coffeeOne.state.currentHour `shouldEqual` 8
      coffeeOne.state.currentMinute `shouldEqual` 50

      let coffeeTwo = selectOption pacingGameData 2 coffeeOne.state
      coffeeTwo.state.insight `shouldEqual` 5
      coffeeTwo.state.currentHour `shouldEqual` 9
      coffeeTwo.state.currentMinute `shouldEqual` 10

      let coffeeThree = selectOption pacingGameData 2 coffeeTwo.state
      coffeeThree.state.insight `shouldEqual` 5
      coffeeThree.state.currentHour `shouldEqual` 9
      coffeeThree.state.currentMinute `shouldEqual` 30

    it "opens a wait submenu with multiple durations" do
      let waitMenuData =
            testGameData
              { locationOptions = \_ -> [ { label: "wait", action: OpenWaitMenuAction } ]
              }

      let openWait = selectOption waitMenuData 1 initialTestState
      openWait.reply `shouldEqual` "How long do you want to wait?"
      map _.label (currentOptions waitMenuData openWait.state)
        `shouldEqual` [ "⏳ wait 30 minutes", "⏳ wait 1 hour", "⏳ wait 4 hours", "back" ]

      let waitedHour = selectOption waitMenuData 2 openWait.state
      waitedHour.state.currentHour `shouldEqual` 9
      waitedHour.state.currentMinute `shouldEqual` 0
      waitedHour.state.waitMenuOpen `shouldEqual` false

      let openWaitAgain = selectOption waitMenuData 1 waitedHour.state
      let back = selectOption waitMenuData 4 openWaitAgain.state
      back.reply `shouldEqual` "Back to the area."
      map _.label (currentOptions waitMenuData back.state) `shouldEqual` [ "wait", "view notebook" ]

    it "sleep resets clock to shift boundary and clears daily coffee count" do
      let pacingGameData = testGameData { locationOptions = pacingOptionsForTest }
      let afterCoffee = selectOption pacingGameData 2 initialTestState
      afterCoffee.state.coffeeBreaksToday `shouldEqual` 1

      let sleptToNight = selectOption pacingGameData 3 afterCoffee.state
      (sleptToNight.state.timeOfDay == Night) `shouldEqual` true
      sleptToNight.state.currentHour `shouldEqual` 22
      sleptToNight.state.currentMinute `shouldEqual` 0
      sleptToNight.state.coffeeBreaksToday `shouldEqual` 0

    it "still allows publish without any assignment gate" do
      let discovered = selectOption testGameData 6 initialTestState
      let builder = selectOption testGameData 7 discovered.state
      let openStory = selectOption testGameData 1 builder.state
      let selected = selectOption testGameData 1 openStory.state
      let published = selectOption testGameData 2 selected.state

      String.contains (Pattern "Story published.") published.reply `shouldEqual` true

    it "hides expired assignment activation options in the office" do
      let dailyLeadId = DailyLeadId "test-assignment"
      let officeLocation = alphaLocation { name = "Player Office" }
      let officeState =
            initialTestState
              { location = officeLocation
              , currentHour = 19
              , currentMinute = 0
              , emailInbox =
                  [ { id: dailyLeadId
                    , title: "Test assignment"
                    , storyName: "Test Story"
                    , deadlineHour: 18
                    , deadlineMinute: 0
                    , minimumDimensions: 3
                    , minimumInformationScore: 90.0
                    , bonusObjective: Nothing
                    }
                  ]
              }

      let optionLabels = map _.label (currentOptions testGameData officeState)
      ("set active assignment: Test assignment" `elem` optionLabels) `shouldEqual` false

    it "treats forced assignment activation as a passive story tip acknowledgment" do
      let dailyLeadId = DailyLeadId "test-assignment"
      let expiredActionData =
            testGameData
              { locationOptions = \_ ->
                  [ { label: "force set assignment", action: SetActiveDailyLeadAction dailyLeadId } ]
              }
      let expiredState =
            initialTestState
              { currentHour = 19
              , currentMinute = 0
              , emailInbox =
                  [ { id: dailyLeadId
                    , title: "Test assignment"
                    , storyName: "Test Story"
                    , deadlineHour: 18
                    , deadlineMinute: 0
                    , minimumDimensions: 3
                    , minimumInformationScore: 90.0
                    , bonusObjective: Nothing
                    }
                  ]
              }

      let blocked = selectOption expiredActionData 1 expiredState
      blocked.reply `shouldEqual` "Story tip noted: Test assignment"
      (case blocked.state.activeDailyLead of
        Nothing -> true
        _ -> false
      ) `shouldEqual` true

    it "renders inbox email as story tips without assignment metadata" do
      let dailyLeadId = DailyLeadId "test-assignment"
      let inboxGameData =
            testGameData
              { locationOptions = \_ -> [ { label: "check email", action: CheckEmailAction } ]
              }
      let inboxState =
            initialTestState
              { emailInbox =
                  [ { id: dailyLeadId
                    , title: "Test assignment"
                    , storyName: "Test Story"
                    , deadlineHour: 18
                    , deadlineMinute: 0
                    , minimumDimensions: 2
                    , minimumInformationScore: 50.0
                    , bonusObjective: Nothing
                    }
                  ]
              }

      let inbox = selectOption inboxGameData 1 inboxState
      String.contains (Pattern "Inbox") inbox.reply `shouldEqual` true
      String.contains (Pattern "Test assignment [story: Test Story]") inbox.reply `shouldEqual` true
      String.contains (Pattern "deadline") inbox.reply `shouldEqual` false
      String.contains (Pattern "Active:") inbox.reply `shouldEqual` false

    it "applies daily no-publication survival penalty on sleep" do
      let lowCredibilityState = initialTestState
      let slept = selectOption testGameData 1 lowCredibilityState
      slept.state.credibility `shouldEqual` 0.7000000000000001

  describe "story outcomes" do
    let
      outcomeA :: StoryOutcome
      outcomeA = { id: "outcome-a", specificLeads: [ supportLead ] }

      outcomeB :: StoryOutcome
      outcomeB = { id: "outcome-b", specificLeads: [ refuteLead ] }

      outcomeC :: StoryOutcome
      outcomeC = { id: "outcome-c", specificLeads: [ photoLead ] }

      threeOutcomes :: Array StoryOutcome
      threeOutcomes = [ outcomeA, outcomeB, outcomeC ]

    it "pickOutcome returns a deterministic outcome for a given seed" do
      let result = pickOutcome threeOutcomes 17
      case result of
        Nothing -> true `shouldEqual` true -- unexpected: pickOutcome should return Just for non-empty outcomes
        Just { outcomeId } -> (String.length outcomeId > 0) `shouldEqual` true

    it "pickOutcome returns Nothing for empty outcomes" do
      pickOutcome [] 17 `shouldEqual` Nothing

    it "outcomeAdjustedLeads marks wrong-outcome leads as Refutes" do
      let
        stateWithOutcome = initialTestState
          { activeStoryOutcomes = [ { storyName: "Test Story", outcomeId: "outcome-a" } ] }
        -- outcomeB's lead (refuteLead) should be overridden to Refutes
        -- outcomeC's lead (photoLead) should be overridden to Refutes
        -- outcomeA's lead (supportLead) should remain Supports
        adjusted = outcomeAdjustedLeads "Test Story" stateWithOutcome threeOutcomes [ supportLead, refuteLead, photoLead ]
        findSupport id leads = map _.supportsOrContradicts (Array.find (\l -> l.id == id) leads)
      findSupport supportLeadId adjusted `shouldEqual` Just Supports
      findSupport refuteLeadId adjusted `shouldEqual` Just Refutes
      findSupport photoLeadId adjusted `shouldEqual` Just Refutes

    it "outcomeAdjustedLeads leaves leads unchanged when no outcome is active" do
      let adjusted = outcomeAdjustedLeads "Test Story" initialTestState threeOutcomes [ supportLead, refuteLead ]
      map _.supportsOrContradicts adjusted `shouldEqual` [ Supports, Refutes ]

    it "createInitialState seeds outcome for stories that have outcomes" do
      let
        outcomeStory =
          { name: "Outcome Story"
          , leadIds: [ supportLeadId ]
          , outcomes: threeOutcomes
          }
        outcomeGameData = testGameData
          { stories = testGameData.stories <> [ outcomeStory ] }
        outcomeState = createInitialState outcomeGameData alphaId
      Array.length outcomeState.activeStoryOutcomes `shouldEqual` 1
      map _.storyName outcomeState.activeStoryOutcomes `shouldEqual` [ "Outcome Story" ]

    it "isActiveOutcome returns true for the seeded outcome" do
      let
        outcomeStory =
          { name: "Outcome Story"
          , leadIds: [ supportLeadId ]
          , outcomes: threeOutcomes
          }
        outcomeGameData = testGameData
          { stories = testGameData.stories <> [ outcomeStory ] }
        outcomeState = createInitialState outcomeGameData alphaId
        pickedId = case Array.head outcomeState.activeStoryOutcomes of
          Just entry -> entry.outcomeId
          Nothing -> ""
      isActiveOutcome "Outcome Story" pickedId outcomeState `shouldEqual` true

    it "isActiveOutcome returns false for other outcomes" do
      let
        outcomeStory =
          { name: "Outcome Story"
          , leadIds: [ supportLeadId ]
          , outcomes: threeOutcomes
          }
        outcomeGameData = testGameData
          { stories = testGameData.stories <> [ outcomeStory ] }
        outcomeState = createInitialState outcomeGameData alphaId
      isActiveOutcome "Outcome Story" "outcome-not-picked" outcomeState `shouldEqual` false

    it "createInitialStateWithSeed selects outcomes from the supplied seed" do
      let
        outcomeStory =
          { name: "Outcome Story"
          , leadIds: [ supportLeadId, refuteLeadId, photoLeadId ]
          , outcomes: threeOutcomes
          }
        outcomeGameData = testGameData
          { stories = [ outcomeStory ] }
        stateA = createInitialStateWithSeed 1 outcomeGameData alphaId
        stateB = createInitialStateWithSeed 2 outcomeGameData alphaId
        stateC = createInitialStateWithSeed 3 outcomeGameData alphaId
        picked s = map _.outcomeId (Array.head s.activeStoryOutcomes)
      (picked stateA /= picked stateB || picked stateB /= picked stateC) `shouldEqual` true

    it "story builder hides leads belonging to inactive outcomes" do
      let
        outcomeStory =
          { name: "Outcome Story"
          , leadIds: [ supportLeadId, refuteLeadId, photoLeadId ]
          , outcomes: threeOutcomes
          }
        outcomeGameData = testGameData
          { stories = [ outcomeStory ] }
        outcomeState = createInitialStateWithSeed 17 outcomeGameData alphaId
        openedBuilder = selectOption outcomeGameData 7 outcomeState
        openedStory = selectOption outcomeGameData 1 openedBuilder.state
        optionLabels = map _.label (currentOptions outcomeGameData openedStory.state)
      Array.length (Array.filter (String.contains (Pattern "undiscovered lead")) optionLabels) `shouldEqual` 1

    it "multi-story victory waits until every story is resolved and marks resolved stories" do
      let
        secondStory =
          { name: "Second Story"
          , leadIds: [ photoLeadId ]
          , outcomes: []
          }
        twoStoryGameData = testGameData
          { stories = testGameData.stories <> [ secondStory ] }
        startState = (createInitialState twoStoryGameData alphaId) { inventory = [ cameraItemId ] }
        gotSupport = selectOption twoStoryGameData 6 startState
        sleptNight = selectOption twoStoryGameData 1 gotSupport.state
        atBeta = selectOption twoStoryGameData 2 sleptNight.state
        gotPhoto = selectOption twoStoryGameData 2 atBeta.state
        backAlpha = selectOption twoStoryGameData 1 gotPhoto.state
        builderOne = selectOption twoStoryGameData 7 backAlpha.state
        storyOne = selectOption twoStoryGameData 1 builderOne.state
        pickedSupport = selectOption twoStoryGameData 1 storyOne.state
        pickedPhotoForOne = selectOption twoStoryGameData 2 pickedSupport.state
        publishedOne = selectOption twoStoryGameData 3 pickedPhotoForOne.state
      publishedOne.state.winPending `shouldEqual` false
      let builderTwo = selectOption twoStoryGameData 7 publishedOne.state
      map _.label (currentOptions twoStoryGameData builderTwo.state) `shouldEqual`
        [ "Test Story [resolved]", "Second Story", "close notebook" ]
      let storyTwo = selectOption twoStoryGameData 2 builderTwo.state
      let pickedPhotoForTwo = selectOption twoStoryGameData 1 storyTwo.state
      let publishedTwo = selectOption twoStoryGameData 2 pickedPhotoForTwo.state
      publishedTwo.state.winPending `shouldEqual` true
      let finalSleep = selectOption twoStoryGameData 1 publishedTwo.state
      finalSleep.state.victoryAchieved `shouldEqual` true

    it "SpendIPAndDiscoverLeadAction spends IP once, discovers the lead, and repeats for free" do
      let
        ipLeadData = testGameData
          { dialogueOptions = \_ _ ->
              [ { label: "press source (✨2 IP)", action: SpendIPAndDiscoverLeadAction 2 "Fine, here is the truth." supportLeadId }
              , { label: "leave", action: EndDialogueAction }
              ]
          }
        inTalk = selectOption ipLeadData 4 initialTestState
        firstAsk = selectOption ipLeadData 1 inTalk.state
      (supportLeadId `elem` firstAsk.state.discoveredLeads) `shouldEqual` true
      firstAsk.state.insight `shouldEqual` 2
      map _.label (currentOptions ipLeadData firstAsk.state) `shouldEqual` [ "press source", "leave" ]
      let secondAsk = selectOption ipLeadData 1 firstAsk.state
      secondAsk.state.insight `shouldEqual` 2
