module Game.API where

import Prelude

import Data.Array as Array
import Data.Foldable (elem, intercalate)
import Data.Int as Int
import Data.Maybe (Maybe(..))
import Data.String.Common as String

newtype LocationId = LocationId String

derive instance eqLocationId :: Eq LocationId

data TimeOfDay
  = Day
  | Night

derive instance eqTimeOfDay :: Eq TimeOfDay

type Location =
  { id :: LocationId
  , name :: String
  , connectsTo :: Array LocationId
  , dayDescription :: String
  , nightDescription :: String
  }

newtype DialogueId = DialogueId String

derive instance eqDialogueId :: Eq DialogueId

instance showDialogueId :: Show DialogueId where
  show (DialogueId id) = "DialogueId(" <> id <> ")"

newtype FactId = FactId String

derive instance eqFactId :: Eq FactId

newtype ItemId = ItemId String

derive instance eqItemId :: Eq ItemId

newtype HypothesisId = HypothesisId String

derive instance eqHypothesisId :: Eq HypothesisId

data FactType
  = InterviewFact
  | ObservationFact
  | PhotoFact
  | DocumentFact

data Support
  = Supports
  | Refutes
  | Neutral

derive instance eqSupport :: Eq Support

data StoryDimension
  = WhoDimension
  | WhatDimension
  | WhenDimension
  | WhereDimension
  | HowDimension

derive instance eqStoryDimension :: Eq StoryDimension

type Fact =
  { id :: FactId
  , description :: String
  , factType :: FactType
  , reliability :: Number
  , falseLead :: Boolean
  , restricted :: Boolean
  , source :: String
  , sourceDialogueId :: Maybe DialogueId
  , relatedTo :: Array HypothesisId
  , dimensions :: Array StoryDimension
  , supportsOrRefutes :: Support
  }

type Hypothesis =
  { id :: HypothesisId
  , description :: String
  }

data OptionAction
  = MoveToAction LocationId
  | SleepAction
  | ReadNoticeBoardAction
  | StartDialogueAction DialogueId
  | SetDialogueNodeAction String String
  | ClearDialogueNodeAction String
  | SpeakAction String
  | SpeakAndDiscoverFactAction String FactId
  | SpeakAndGainItemAction String ItemId
  | SpeakAndAdjustTrustAction DialogueId Number String
  | SpeakAdjustTrustAndGainItemAction DialogueId Number String ItemId
  | SpeakAdjustTrustAndDiscoverFactAction DialogueId Number String FactId
  | UseCameraAction String FactId
  | OpenStoryBuilderAction
  | SelectStoryFactAction FactId
  | DeselectStoryFactAction FactId
  | PublishStoryAction
  | CloseStoryBuilderAction
  | EndDialogueAction
  | ViewNotebookAction
  | ShowPeopleNotebookAction
  | ShowEvidenceNotebookAction
  | ShowStoriesNotebookAction
  | CloseNotebookAction
  | SpendIPAndSpeakAction Int String
  | SpendPatienceAndSpeakAction DialogueId Int String

type PlayerOption =
  { label :: String
  , action :: OptionAction
  }

type GameData =
  { findLocation :: LocationId -> Maybe Location
  , findFact :: FactId -> Maybe Fact
  , hypotheses :: Array Hypothesis
  , itemName :: ItemId -> String
  , locationOptions :: GameState -> Array PlayerOption
  , dialogueOptions :: GameState -> DialogueId -> Array PlayerOption
  , describeDialogue :: DialogueId -> String
  , dialogueGreeting :: DialogueId -> String
  , notebookEntryForDialogue :: DialogueId -> String
  }

type NPCTrust =
  { dialogueId :: DialogueId
  , trust :: Number
  }

type PublishedStory =
  { facts :: Array FactId
  , truth :: Number
  , coherence :: Number
  , completeness :: Number
  }

type GameState =
  { location :: Location
  , timeOfDay :: TimeOfDay
  , activeDialogue :: Maybe DialogueId
  , activeDialogueNode :: Maybe String
  , notebookOpen :: Boolean
  , storyBuilderOpen :: Boolean
  , metDialogues :: Array DialogueId
  , npcTrust :: Array NPCTrust
  , discoveredFacts :: Array FactId
  , selectedStoryFacts :: Array FactId
  , inventory :: Array ItemId
  , credibility :: Number
  , insight :: Int
  , maxInsight :: Int
  , npcPatience :: Array { dialogueId :: DialogueId, patience :: Int }
  , dailyPublishedStories :: Array PublishedStory
  , winPending :: Boolean
  , gameOver :: Boolean
  , victoryAchieved :: Boolean
  , noticeBoard :: Array String
  }

type StepResult =
  { state :: GameState
  , reply :: String
  }

createInitialState :: GameData -> LocationId -> GameState
createInitialState gameData startLocationId =
  { location: resolveLocation gameData startLocationId
  , timeOfDay: Day
  , activeDialogue: Nothing
  , activeDialogueNode: Nothing
  , notebookOpen: false
  , storyBuilderOpen: false
  , metDialogues: []
  , npcTrust: []
  , discoveredFacts: []
  , selectedStoryFacts: []
  , inventory: []
  , credibility: 0.8
  , insight: 3
  , maxInsight: 5
  , npcPatience: []
  , dailyPublishedStories: []
  , winPending: false
  , gameOver: false
  , victoryAchieved: false
  , noticeBoard: [ "Lead: Noise complaint at the marina last night." ]
  }

resolveLocation :: GameData -> LocationId -> Location
resolveLocation gameData locationId =
  case gameData.findLocation locationId of
    Just location -> location
    Nothing ->
      { id: locationId
      , name: "Unknown"
      , connectsTo: []
      , dayDescription: "Nothing useful stands out here."
      , nightDescription: "Nothing useful stands out here in the dark."
      }

describeTimeOfDay :: TimeOfDay -> String
describeTimeOfDay timeOfDay =
  case timeOfDay of
    Day -> "Day"
    Night -> "Night"

locationDescription :: Location -> TimeOfDay -> String
locationDescription location timeOfDay =
  case timeOfDay of
    Day -> location.dayDescription
    Night -> location.nightDescription

describeLocation :: GameData -> GameState -> String
describeLocation gameData { location, timeOfDay, activeDialogue, notebookOpen } =
  case activeDialogue, notebookOpen of
    Just dialogueId, _ ->
      "You are talking to the " <> gameData.describeDialogue dialogueId <> " in the " <> String.toLower location.name <> "."

    Nothing, true ->
      "You are reading your notebook in the " <> String.toLower location.name <> "."

    Nothing, false ->
      "Time: " <> describeTimeOfDay timeOfDay <> "\n"
        <> "Location: " <> location.name <> "\n"
        <> locationDescription location timeOfDay

canMoveTo :: LocationId -> GameState -> Boolean
canMoveTo destination { location } = elem destination location.connectsTo

currentOptions :: GameData -> GameState -> Array PlayerOption
currentOptions gameData state@{ activeDialogue, notebookOpen, storyBuilderOpen, gameOver, victoryAchieved } =
  if gameOver || victoryAchieved then
    []
  else
    case activeDialogue, notebookOpen, storyBuilderOpen of
      Just dialogueId, _, _ ->
        gameData.dialogueOptions state dialogueId

      Nothing, true, _ ->
        [ { label: "people", action: ShowPeopleNotebookAction }
        , { label: "evidence", action: ShowEvidenceNotebookAction }
        , { label: "stories", action: ShowStoriesNotebookAction }
        , { label: "close notebook", action: CloseNotebookAction }
        ]

      Nothing, false, true ->
        storyBuilderOptions gameData state

      Nothing, false, false ->
        gameData.locationOptions state
          <> [ { label: "view notebook", action: ViewNotebookAction } ]

optionsText :: GameData -> GameState -> String
optionsText gameData state =
  intercalate "\n"
    (Array.mapWithIndex
      (\index option -> show (index + 1) <> " " <> option.label)
      (currentOptions gameData state)
    )

addMetDialogue :: DialogueId -> Array DialogueId -> Array DialogueId
addMetDialogue dialogueId metDialogues =
  if elem dialogueId metDialogues then metDialogues else metDialogues <> [ dialogueId ]

addDiscoveredFact :: FactId -> Array FactId -> Array FactId
addDiscoveredFact factId discoveredFacts =
  if elem factId discoveredFacts then discoveredFacts else discoveredFacts <> [ factId ]

addItem :: ItemId -> Array ItemId -> Array ItemId
addItem itemId inventory =
  if elem itemId inventory then inventory else inventory <> [ itemId ]

addSelectedStoryFact :: FactId -> Array FactId -> Array FactId
addSelectedStoryFact factId selectedStoryFacts =
  if elem factId selectedStoryFacts then selectedStoryFacts else selectedStoryFacts <> [ factId ]

removeSelectedStoryFact :: FactId -> Array FactId -> Array FactId
removeSelectedStoryFact factId selectedStoryFacts =
  Array.filter (_ /= factId) selectedStoryFacts

clampTrust :: Number -> Number
clampTrust trust = max 0.0 (min 1.0 trust)

clampCredibility :: Number -> Number
clampCredibility credibility = max 0.0 (min 1.0 credibility)

isAtOrBelowZero :: Number -> Boolean
isAtOrBelowZero value = value <= 1.0e-9

trustFor :: DialogueId -> GameState -> Number
trustFor dialogueId { npcTrust } =
  case Array.find (\entry -> entry.dialogueId == dialogueId) npcTrust of
    Just entry -> entry.trust
    Nothing -> 0.5

setTrust :: DialogueId -> Number -> Array NPCTrust -> Array NPCTrust
setTrust dialogueId trust npcTrust =
  let
    nextEntry = { dialogueId, trust: clampTrust trust }
  in
    case Array.findIndex (\entry -> entry.dialogueId == dialogueId) npcTrust of
      Just index -> Array.updateAt index nextEntry npcTrust # case _ of
        Just updated -> updated
        Nothing -> npcTrust
      Nothing -> npcTrust <> [ nextEntry ]

adjustTrust :: DialogueId -> Number -> GameState -> GameState
adjustTrust dialogueId delta state =
  let
    nextTrust = trustFor dialogueId state + delta
  in
    state { npcTrust = setTrust dialogueId nextTrust state.npcTrust }

adjustCredibility :: Number -> GameState -> GameState
adjustCredibility delta state =
  state { credibility = clampCredibility (state.credibility + delta) }

adjustAllTrust :: Number -> GameState -> GameState
adjustAllTrust delta state =
  state
    { npcTrust =
        map
          (\entry -> entry { trust = clampTrust (entry.trust + delta) })
          state.npcTrust
    }

addUniqueDialogueId :: DialogueId -> Array DialogueId -> Array DialogueId
addUniqueDialogueId dialogueId dialogueIds =
  if elem dialogueId dialogueIds then dialogueIds else dialogueIds <> [ dialogueId ]

sourceDialogueIds :: Array Fact -> Array DialogueId
sourceDialogueIds facts =
  Array.foldl
    (\acc fact ->
      case fact.sourceDialogueId of
        Just dialogueId -> addUniqueDialogueId dialogueId acc
        Nothing -> acc
    )
    []
    facts

-- | Returns starting patience for an NPC based on current trust level.
startingPatience :: Number -> Int
startingPatience trust
  | trust >= 0.7 = 120
  | trust >= 0.4 = 100
  | otherwise = 80

-- | Returns remaining patience for the given NPC, defaulting to trust-derived starting value.
patienceFor :: DialogueId -> GameState -> Int
patienceFor dialogueId state =
  case Array.find (\entry -> entry.dialogueId == dialogueId) state.npcPatience of
    Just entry -> entry.patience
    Nothing -> startingPatience (trustFor dialogueId state)

setPatienceEntry :: DialogueId -> Int -> Array { dialogueId :: DialogueId, patience :: Int } -> Array { dialogueId :: DialogueId, patience :: Int }
setPatienceEntry dialogueId patience npcPatience =
  let nextEntry = { dialogueId, patience }
  in
    case Array.findIndex (\entry -> entry.dialogueId == dialogueId) npcPatience of
      Just index -> Array.updateAt index nextEntry npcPatience # case _ of
        Just updated -> updated
        Nothing -> npcPatience
      Nothing -> npcPatience <> [ nextEntry ]

-- | Deducts `cost` patience from the given NPC.
depletePatience :: DialogueId -> Int -> GameState -> GameState
depletePatience dialogueId cost state =
  let next = patienceFor dialogueId state - cost
  in state { npcPatience = setPatienceEntry dialogueId next state.npcPatience }

-- | Returns true when the player's trust with the NPC meets the threshold.
trustGate :: DialogueId -> Number -> GameState -> Boolean
trustGate dialogueId minTrust state = trustFor dialogueId state >= minTrust

-- | Returns true when player credibility meets the threshold.
credibilityGate :: Number -> GameState -> Boolean
credibilityGate minCredibility state = state.credibility >= minCredibility

-- | Returns true when the player has discovered the given fact.
factGate :: FactId -> GameState -> Boolean
factGate factId state = elem factId state.discoveredFacts

-- | Returns true when the current time of day matches.
timeGate :: TimeOfDay -> GameState -> Boolean
timeGate requiredTime state = state.timeOfDay == requiredTime

applyPublishConsequences :: Number -> Array Fact -> GameState -> GameState
applyPublishConsequences truth facts state =
  let
    sourceIds = sourceDialogueIds facts

    trustDelta =
      if truth >= 0.7 then
        0.1
      else
        -0.1

    credibilityDelta =
      if truth >= 0.7 then
        0.1
      else if truth < 0.5 then
        -0.1
      else
        0.0

    withTrust = Array.foldl (\nextState dialogueId -> adjustTrust dialogueId trustDelta nextState) state sourceIds
    withWinFlag =
      withTrust
        { winPending = truth >= 0.9 && completenessScore facts >= 0.8
        }
  in
    adjustCredibility credibilityDelta withWinFlag

renderNoticeBoard :: GameState -> String
renderNoticeBoard { noticeBoard } =
  if Array.null noticeBoard then
    "Notice Board\nNo notices posted."
  else
    "Notice Board\n" <> intercalate "\n" (map (\line -> "- " <> line) noticeBoard)

renderPeopleNotebook :: GameData -> GameState -> String
renderPeopleNotebook gameData { metDialogues } =
  if Array.null metDialogues then
    "none"
  else
    intercalate " | " (map gameData.notebookEntryForDialogue metDialogues)

describeFactType :: FactType -> String
describeFactType factType =
  case factType of
    InterviewFact -> "interview"
    ObservationFact -> "observation"
    PhotoFact -> "photo"
    DocumentFact -> "document"

renderEvidenceNotebook :: GameData -> GameState -> String
renderEvidenceNotebook gameData { discoveredFacts } =
  if Array.null discoveredFacts then
    "none"
  else
    intercalate " | "
      (Array.mapMaybe
        (\factId -> do
          fact <- gameData.findFact factId
          pure (describeFactType fact.factType <> ": " <> fact.description)
        )
        discoveredFacts
      )

hypothesisConfidence :: GameData -> GameState -> HypothesisId -> Number
hypothesisConfidence gameData { discoveredFacts } hypothesisId =
  let
    relatedFacts =
      Array.mapMaybe
        (\factId -> do
          fact <- gameData.findFact factId
          if elem hypothesisId fact.relatedTo then Just fact else Nothing
        )
        discoveredFacts

    supportSum =
      Array.foldl
        (\acc fact ->
          case fact.supportsOrRefutes of
            Supports -> acc + fact.reliability
            _ -> acc
        )
        0.0
        relatedFacts

    refuteSum =
      Array.foldl
        (\acc fact ->
          case fact.supportsOrRefutes of
            Refutes -> acc + fact.reliability
            _ -> acc
        )
        0.0
        relatedFacts

    denominator = supportSum + refuteSum
  in
    if denominator == 0.0 then
      0.5
    else
      supportSum / denominator

renderStoriesNotebook :: GameData -> GameState -> String
renderStoriesNotebook gameData state =
  if Array.null gameData.hypotheses then
    "none"
  else
    intercalate " | "
      (map
        (\hypothesis ->
          hypothesis.description <> " (confidence: " <> show (hypothesisConfidence gameData state hypothesis.id) <> ")"
        )
        gameData.hypotheses
      )

storyBuilderOptions :: GameData -> GameState -> Array PlayerOption
storyBuilderOptions gameData { discoveredFacts, selectedStoryFacts } =
  let
    factOptions =
      Array.mapMaybe
        (\factId -> do
          fact <- gameData.findFact factId
          if elem factId selectedStoryFacts then
            Just { label: "[x] - " <> fact.description, action: DeselectStoryFactAction factId }
          else
            Just { label: "[ ] - " <> fact.description, action: SelectStoryFactAction factId }
        )
        discoveredFacts
  in
    factOptions
      <> [ { label: "publish story", action: PublishStoryAction }
         , { label: "close story builder", action: CloseStoryBuilderAction }
         ]

renderNotebook :: GameData -> GameState -> String
renderNotebook gameData state =
  "Notebook\n"
    <> "people: " <> renderPeopleNotebook gameData state <> "\n"
    <> "evidence: " <> renderEvidenceNotebook gameData state <> "\n"
    <> "stories: " <> renderStoriesNotebook gameData state

speechLine :: String -> String
speechLine line = "💬 " <> line

discoverFactReply :: GameData -> FactId -> String -> GameState -> String
discoverFactReply gameData factId baseReply state =
  if elem factId state.discoveredFacts then
    baseReply
  else
    case gameData.findFact factId of
      Just fact -> baseReply <> "\nNew fact discovered: " <> fact.description
      Nothing -> baseReply

discoverFact :: GameData -> FactId -> String -> GameState -> StepResult
discoverFact gameData factId baseReply state =
  let
    isNew = not (elem factId state.discoveredFacts)
    nextState = state
      { discoveredFacts = addDiscoveredFact factId state.discoveredFacts
      , insight = if isNew then min state.maxInsight (state.insight + 1) else state.insight
      }
  in
    { state: nextState
    , reply: discoverFactReply gameData factId baseReply state
    }

gainItemReply :: GameData -> ItemId -> String -> GameState -> String
gainItemReply gameData itemId baseReply state =
  if elem itemId state.inventory then
    baseReply
  else
    baseReply <> "\nNew item acquired: " <> gameData.itemName itemId

gainItem :: GameData -> ItemId -> String -> GameState -> StepResult
gainItem gameData itemId baseReply state =
  { state: state { inventory = addItem itemId state.inventory }
  , reply: gainItemReply gameData itemId baseReply state
  }

selectedFacts :: GameData -> GameState -> Array Fact
selectedFacts gameData { selectedStoryFacts } =
  Array.mapMaybe gameData.findFact selectedStoryFacts

truthScore :: Array Fact -> Number
truthScore facts =
  if Array.null facts then
    0.0
  else
    let
      total =
        Array.foldl
          (\acc fact ->
            if fact.falseLead then
              acc
            else
              acc + fact.reliability
          )
          0.0
          facts
    in
      total / Int.toNumber (Array.length facts)

coherenceScore :: Array Fact -> Number
coherenceScore facts =
  if Array.null facts then
    0.0
  else
    let
      allHypotheses =
        Array.foldl
          (\acc fact ->
            Array.foldl
              (\accInner hypothesisId ->
                if elem hypothesisId accInner then accInner else accInner <> [ hypothesisId ]
              )
              acc
              fact.relatedTo
          )
          []
          facts

      maxCount =
        Array.foldl
          (\acc hypothesisId ->
            let
              count = Array.length (Array.filter (\fact -> elem hypothesisId fact.relatedTo) facts)
            in
              if count > acc then count else acc
          )
          0
          allHypotheses
    in
      Int.toNumber maxCount / Int.toNumber (Array.length facts)

completenessScore :: Array Fact -> Number
completenessScore facts =
  if Array.null facts then
    0.0
  else
    let
      coveredDimensions =
        Array.foldl
          (\acc fact ->
            Array.foldl
              (\accInner dimension ->
                if elem dimension accInner then accInner else accInner <> [ dimension ]
              )
              acc
              fact.dimensions
          )
          []
          facts
    in
      Int.toNumber (Array.length coveredDimensions) / 5.0

renderDayEndReport :: GameData -> GameState -> String
renderDayEndReport gameData state =
  let
    stories = state.dailyPublishedStories
    primaryHypId = case Array.head gameData.hypotheses of
      Just hyp -> hyp.id
      Nothing -> HypothesisId ""
  in
    if Array.null stories then
      ""
    else
      intercalate "\n\n"
        (Array.mapWithIndex
          (\idx story ->
            "— Story " <> show (idx + 1) <> "\n"
              <> intercalate "\n"
                (Array.mapMaybe
                  (\factId -> do
                    fact <- gameData.findFact factId
                    let
                      isTrue = elem primaryHypId fact.relatedTo && fact.supportsOrRefutes == Supports
                      verdict = if isTrue then "TRUE!" else "FALSE!"
                      impact = show (Int.round (fact.reliability * 10.0))
                    pure ("- " <> fact.description <> " | " <> verdict <> " " <> (if isTrue then "+" else "-") <> impact)
                  )
                  story.facts
                )
          )
          stories
        )

publishStory :: GameData -> GameState -> StepResult
publishStory gameData state =
  let
    facts = selectedFacts gameData state
  in
    if Array.null facts then
      { state
      , reply: "Select at least one fact before publishing."
      }
    else
      let
        truth = truthScore facts
        coherence = coherenceScore facts
        completeness = completenessScore facts
        story = { facts: map (\fact -> fact.id) facts, truth, coherence, completeness }
        withConsequences = applyPublishConsequences truth facts state
        withStorageState = withConsequences
          { dailyPublishedStories = state.dailyPublishedStories <> [ story ]
          , storyBuilderOpen = false
          , selectedStoryFacts = []
          }
      in
        { state: withStorageState
        , reply:
            "Story published.\n"
              <> "truth: " <> show truth <> "\n"
              <> "coherence: " <> show coherence <> "\n"
              <> "completeness: " <> show completeness <> "\n"
              <> "credibility: " <> show withConsequences.credibility
        }

applyAction :: GameData -> OptionAction -> GameState -> StepResult
applyAction gameData action state =
  case action of
    MoveToAction destination ->
      if canMoveTo destination state then
        let
          destinationLocation = resolveLocation gameData destination
        in
          { state:
              { location: destinationLocation
              , timeOfDay: state.timeOfDay
              , activeDialogue: Nothing
              , activeDialogueNode: Nothing
              , notebookOpen: false
              , storyBuilderOpen: false
              , metDialogues: state.metDialogues
              , npcTrust: state.npcTrust
              , discoveredFacts: state.discoveredFacts
              , selectedStoryFacts: state.selectedStoryFacts
              , inventory: state.inventory
              , credibility: state.credibility
              , insight: state.insight
              , maxInsight: state.maxInsight
              , npcPatience: state.npcPatience
              , dailyPublishedStories: state.dailyPublishedStories
              , winPending: state.winPending
              , gameOver: state.gameOver
              , victoryAchieved: state.victoryAchieved
              , noticeBoard: state.noticeBoard
              }
          , reply: "You move to " <> destinationLocation.name <> "."
          }
      else
        { state
        , reply: "You cannot move there right now."
        }

    SleepAction ->
      let
        nextTimeOfDay = case state.timeOfDay of
          Day -> Night
          Night -> Day

        nextLabel = String.toLower (describeTimeOfDay nextTimeOfDay)

        afterSleep = state
          { timeOfDay = nextTimeOfDay
          , insight = min state.maxInsight (state.insight + 3)
          , npcPatience = []
          , dailyPublishedStories = []
          }

        endgameState =
          if isAtOrBelowZero afterSleep.credibility then
            afterSleep
              { credibility = 0.0
              , gameOver = true
              , winPending = false
              }
          else if afterSleep.winPending then
            afterSleep
              { victoryAchieved = true
              , winPending = false
              }
          else
            afterSleep

        endgameLine =
          if endgameState.gameOver then
            "\nYou've been fired. Game Over."
          else if endgameState.victoryAchieved then
            "\nYour story breaks the case wide open. Career advances!"
          else
            ""

        dayReportHeader =
          if Array.null state.dailyPublishedStories then
            ""
          else
            renderDayEndReport gameData state <> "\n"
      in
        { state: endgameState
        , reply:
            dayReportHeader
              <> "You sleep for a while. It is now " <> nextLabel <> "."
              <> endgameLine
        }

    ReadNoticeBoardAction ->
      { state
      , reply: renderNoticeBoard state
      }

    StartDialogueAction dialogueId ->
      { state:
          state
            { activeDialogue = Just dialogueId
            , activeDialogueNode = Nothing
            , notebookOpen = false
            , metDialogues = addMetDialogue dialogueId state.metDialogues
            }
      , reply: speechLine (gameData.dialogueGreeting dialogueId)
      }

    SetDialogueNodeAction nodeId line ->
      { state: state { activeDialogueNode = Just nodeId }
      , reply: speechLine line
      }

    ClearDialogueNodeAction line ->
      { state: state { activeDialogueNode = Nothing }
      , reply: speechLine line
      }

    SpendIPAndSpeakAction cost line ->
      if state.insight >= cost then
        { state: state { insight = state.insight - cost }
        , reply: speechLine line
        }
      else
        { state
        , reply: "You don't feel you have enough leverage to ask that right now."
        }

    SpendPatienceAndSpeakAction dialogueId cost line ->
      let
        remaining = patienceFor dialogueId state - cost
        nextState = depletePatience dialogueId cost state
      in
        if remaining <= 0 then
          { state: nextState { activeDialogue = Nothing, activeDialogueNode = Nothing }
          , reply: speechLine line <> "\nThey've had enough questions for now."
          }
        else
          { state: nextState
          , reply: speechLine line
          }

    SpeakAction line ->
      { state
      , reply: speechLine line
      }

    SpeakAndDiscoverFactAction line factId ->
      discoverFact gameData factId (speechLine line) state

    SpeakAndGainItemAction line itemId ->
      gainItem gameData itemId (speechLine line) state

    SpeakAndAdjustTrustAction dialogueId delta line ->
      { state: adjustTrust dialogueId delta state
      , reply: speechLine line
      }

    SpeakAdjustTrustAndGainItemAction dialogueId delta line itemId ->
      let
        nextState = adjustTrust dialogueId delta state
      in
        gainItem gameData itemId (speechLine line) nextState

    SpeakAdjustTrustAndDiscoverFactAction dialogueId delta line factId ->
      let
        nextState = adjustTrust dialogueId delta state
      in
        discoverFact gameData factId (speechLine line) nextState

    UseCameraAction line factId ->
      discoverFact gameData factId line state

    OpenStoryBuilderAction ->
      { state: state { storyBuilderOpen = true, notebookOpen = false }
      , reply: "Story builder opened. Select facts to include."
      }

    SelectStoryFactAction factId ->
      if elem factId state.discoveredFacts then
        { state: state { selectedStoryFacts = addSelectedStoryFact factId state.selectedStoryFacts }
        , reply: "Fact selected for story."
        }
      else
        { state
        , reply: "You cannot select a fact you have not discovered."
        }

    DeselectStoryFactAction factId ->
      { state: state { selectedStoryFacts = removeSelectedStoryFact factId state.selectedStoryFacts }
      , reply: "Fact removed from story."
      }

    PublishStoryAction ->
      publishStory gameData state

    CloseStoryBuilderAction ->
      { state: state { storyBuilderOpen = false, selectedStoryFacts = [] }
      , reply: "You step away from the typewriter."
      }

    EndDialogueAction ->
      { state: state { activeDialogue = Nothing, activeDialogueNode = Nothing }
      , reply: "Goodbye!"
      }

    ViewNotebookAction ->
      { state: state { notebookOpen = true }
      , reply: "Notebook opened. Choose a section."
      }

    ShowPeopleNotebookAction ->
      { state
      , reply: "People\n" <> renderPeopleNotebook gameData state
      }

    ShowEvidenceNotebookAction ->
      { state
      , reply: "Evidence\n" <> renderEvidenceNotebook gameData state
      }

    ShowStoriesNotebookAction ->
      { state
      , reply: "Stories\n" <> renderStoriesNotebook gameData state
      }

    CloseNotebookAction ->
      { state: state { notebookOpen = false }
      , reply: "You close the notebook."
      }

selectOption :: GameData -> Int -> GameState -> StepResult
selectOption gameData pickedIndex state =
  case Array.index (currentOptions gameData state) (pickedIndex - 1) of
    Nothing ->
      { state
      , reply: "Invalid option. Available options:\n" <> optionsText gameData state
      }

    Just selected ->
      applyAction gameData selected.action state

handleChoiceInput :: GameData -> Int -> GameState -> StepResult
handleChoiceInput = selectOption

handleTextInput :: GameData -> String -> GameState -> StepResult
handleTextInput gameData _ state =
  { state
  , reply: "Text parsing is disabled. Pick one of the available options instead:\n" <> optionsText gameData state
  }
