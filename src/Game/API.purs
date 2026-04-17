module Game.API where

import Prelude

import Data.Array as Array
import Data.Foldable (elem, intercalate)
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

type Fact =
  { id :: FactId
  , description :: String
  , factType :: FactType
  , reliability :: Number
  , restricted :: Boolean
  , source :: String
  , relatedTo :: Array HypothesisId
  , supportsOrRefutes :: Support
  }

type Hypothesis =
  { id :: HypothesisId
  , description :: String
  }

data OptionAction
  = MoveToAction LocationId
  | SleepAction
  | StartDialogueAction DialogueId
  | SpeakAction String
  | SpeakAndDiscoverFactAction String FactId
  | SpeakAndGainItemAction String ItemId
  | SpeakAndAdjustTrustAction DialogueId Number String
  | SpeakAdjustTrustAndGainItemAction DialogueId Number String ItemId
  | SpeakAdjustTrustAndDiscoverFactAction DialogueId Number String FactId
  | UseCameraAction String FactId
  | EndDialogueAction
  | ViewNotebookAction
  | ShowPeopleNotebookAction
  | ShowEvidenceNotebookAction
  | ShowStoriesNotebookAction
  | CloseNotebookAction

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

type GameState =
  { location :: Location
  , timeOfDay :: TimeOfDay
  , activeDialogue :: Maybe DialogueId
  , notebookOpen :: Boolean
  , metDialogues :: Array DialogueId
  , npcTrust :: Array NPCTrust
  , discoveredFacts :: Array FactId
  , inventory :: Array ItemId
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
  , notebookOpen: false
  , metDialogues: []
  , npcTrust: []
  , discoveredFacts: []
  , inventory: []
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
currentOptions gameData state@{ activeDialogue, notebookOpen } =
  case activeDialogue, notebookOpen of
    Just dialogueId, _ ->
      gameData.dialogueOptions state dialogueId

    Nothing, true ->
      [ { label: "people", action: ShowPeopleNotebookAction }
      , { label: "evidence", action: ShowEvidenceNotebookAction }
      , { label: "stories", action: ShowStoriesNotebookAction }
      , { label: "close notebook", action: CloseNotebookAction }
      ]

    Nothing, false ->
      gameData.locationOptions state
        <> [ { label: "view notebook", action: ViewNotebookAction } ]

optionsText :: GameData -> GameState -> String
optionsText gameData state =
  intercalate ", "
    (Array.mapWithIndex
      (\index option -> show (index + 1) <> ". " <> option.label)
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

clampTrust :: Number -> Number
clampTrust trust = max 0.0 (min 1.0 trust)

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

renderNotebook :: GameData -> GameState -> String
renderNotebook gameData state =
  "Notebook\n"
    <> "people: " <> renderPeopleNotebook gameData state <> "\n"
    <> "evidence: " <> renderEvidenceNotebook gameData state <> "\n"
    <> "stories: " <> renderStoriesNotebook gameData state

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
  { state: state { discoveredFacts = addDiscoveredFact factId state.discoveredFacts }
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
              , notebookOpen: false
              , metDialogues: state.metDialogues
              , npcTrust: state.npcTrust
              , discoveredFacts: state.discoveredFacts
                , inventory: state.inventory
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
      in
        { state: state { timeOfDay = nextTimeOfDay }
        , reply: "You sleep for a while. It is now " <> nextLabel <> "."
        }

    StartDialogueAction dialogueId ->
      { state:
          state
            { activeDialogue = Just dialogueId
        , notebookOpen = false
            , metDialogues = addMetDialogue dialogueId state.metDialogues
            }
      , reply: gameData.dialogueGreeting dialogueId
      }

    SpeakAction line ->
      { state
      , reply: line
      }

    SpeakAndDiscoverFactAction line factId ->
      discoverFact gameData factId line state

    SpeakAndGainItemAction line itemId ->
      gainItem gameData itemId line state

    SpeakAndAdjustTrustAction dialogueId delta line ->
      { state: adjustTrust dialogueId delta state
      , reply: line
      }

    SpeakAdjustTrustAndGainItemAction dialogueId delta line itemId ->
      let
        nextState = adjustTrust dialogueId delta state
      in
        gainItem gameData itemId line nextState

    SpeakAdjustTrustAndDiscoverFactAction dialogueId delta line factId ->
      let
        nextState = adjustTrust dialogueId delta state
      in
        discoverFact gameData factId line nextState

    UseCameraAction line factId ->
      discoverFact gameData factId line state

    EndDialogueAction ->
      { state: state { activeDialogue = Nothing }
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
      , reply: "Invalid option. Available options: " <> optionsText gameData state
      }

    Just selected ->
      applyAction gameData selected.action state

handleChoiceInput :: GameData -> Int -> GameState -> StepResult
handleChoiceInput = selectOption

handleTextInput :: GameData -> String -> GameState -> StepResult
handleTextInput gameData _ state =
  { state
  , reply: "Text parsing is disabled. Pick one of the available options instead: " <> optionsText gameData state
  }
