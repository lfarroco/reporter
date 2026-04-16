module Game.API where

import Prelude

import Data.Array as Array
import Data.Foldable (elem, intercalate)
import Data.Maybe (Maybe(..))
import Data.String.Common as String

newtype LocationId = LocationId String

derive instance eqLocationId :: Eq LocationId

type Location =
  { id :: LocationId
  , name :: String
  , connectsTo :: Array LocationId
  }

newtype DialogueId = DialogueId String

derive instance eqDialogueId :: Eq DialogueId

data OptionAction
  = DrinkWaterAction
  | MoveToAction LocationId
  | StartDialogueAction DialogueId
  | SpeakAction String
  | EndDialogueAction
  | ViewNotebookAction

type PlayerOption =
  { label :: String
  , action :: OptionAction
  }

type GameData =
  { findLocation :: LocationId -> Maybe Location
  , locationOptions :: LocationId -> Array PlayerOption
  , dialogueOptions :: DialogueId -> Array PlayerOption
  , describeDialogue :: DialogueId -> String
  , dialogueGreeting :: DialogueId -> String
  , notebookEntryForDialogue :: DialogueId -> String
  }

type GameState =
  { location :: Location
  , activeDialogue :: Maybe DialogueId
  , metDialogues :: Array DialogueId
  }

type StepResult =
  { state :: GameState
  , reply :: String
  }

createInitialState :: GameData -> LocationId -> GameState
createInitialState gameData startLocationId =
  { location: resolveLocation gameData startLocationId
  , activeDialogue: Nothing
  , metDialogues: []
  }

resolveLocation :: GameData -> LocationId -> Location
resolveLocation gameData locationId =
  case gameData.findLocation locationId of
    Just location -> location
    Nothing ->
      { id: locationId
      , name: "Unknown"
      , connectsTo: []
      }

describeLocation :: GameData -> GameState -> String
describeLocation gameData { location, activeDialogue } =
  case activeDialogue of
    Nothing -> "You are in the " <> String.toLower location.name <> "."
    Just dialogueId ->
      "You are talking to the " <> gameData.describeDialogue dialogueId <> " in the " <> String.toLower location.name <> "."

canMoveTo :: LocationId -> GameState -> Boolean
canMoveTo destination { location } = elem destination location.connectsTo

currentOptions :: GameData -> GameState -> Array PlayerOption
currentOptions gameData { location, activeDialogue } =
  let
    baseOptions =
      case activeDialogue of
        Nothing -> gameData.locationOptions location.id
        Just dialogueId -> gameData.dialogueOptions dialogueId
  in
    baseOptions <> [ { label: "view notebook", action: ViewNotebookAction } ]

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

renderNotebook :: GameData -> GameState -> String
renderNotebook gameData { metDialogues } =
  if Array.null metDialogues then
    "Notebook is empty. You have not met anyone yet."
  else
    "Notebook entries: "
      <> intercalate " | " (map gameData.notebookEntryForDialogue metDialogues)

applyAction :: GameData -> OptionAction -> GameState -> StepResult
applyAction gameData action state =
  case action of
    DrinkWaterAction ->
      { state
      , reply: "You drink water."
      }

    MoveToAction destination ->
      if canMoveTo destination state then
        let
          destinationLocation = resolveLocation gameData destination
        in
          { state:
              { location: destinationLocation
              , activeDialogue: Nothing
              , metDialogues: state.metDialogues
              }
          , reply: "You move to " <> destinationLocation.name <> "."
          }
      else
        { state
        , reply: "You cannot move there right now."
        }

    StartDialogueAction dialogueId ->
      { state:
          state
            { activeDialogue = Just dialogueId
            , metDialogues = addMetDialogue dialogueId state.metDialogues
            }
      , reply: gameData.dialogueGreeting dialogueId
      }

    SpeakAction line ->
      { state
      , reply: line
      }

    EndDialogueAction ->
      { state: state { activeDialogue = Nothing }
      , reply: "You end the conversation."
      }

    ViewNotebookAction ->
      { state
      , reply: renderNotebook gameData state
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
