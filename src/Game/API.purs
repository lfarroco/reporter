module Game.API where

import Prelude

import Data.Array as Array
import Data.Foldable (elem, intercalate)
import Data.Maybe (Maybe(..))
import Data.String.Common as String

data LocationId
  = HouseId
  | MainStreetId

derive instance eqLocationId :: Eq LocationId

type Location =
  { id :: LocationId
  , name :: String
  , connectsTo :: Array LocationId
  }

houseLocation :: Location
houseLocation =
  { id: HouseId
  , name: "House"
  , connectsTo: [ MainStreetId ]
  }

mainStreetLocation :: Location
mainStreetLocation =
  { id: MainStreetId
  , name: "Main Street"
  , connectsTo: [ HouseId ]
  }

findLocation :: LocationId -> Location
findLocation HouseId = houseLocation
findLocation MainStreetId = mainStreetLocation

data DialogueId
  = DogDialogueId

derive instance eqDialogueId :: Eq DialogueId

data OptionAction
  = DrinkWaterAction
  | MoveToAction LocationId
  | StartDialogueAction DialogueId
  | DialogueWoofAction
  | EndDialogueAction

type PlayerOption =
  { label :: String
  , action :: OptionAction
  }

locationOptions :: Location -> Array PlayerOption
locationOptions location =
  case location.id of
    HouseId ->
      [ { label: "drink water", action: DrinkWaterAction }
      , { label: "exit to Main Street", action: MoveToAction MainStreetId }
      ]

    MainStreetId ->
      [ { label: "enter home", action: MoveToAction HouseId }
      , { label: "talk to dog", action: StartDialogueAction DogDialogueId }
      ]

dialogueOptions :: DialogueId -> Array PlayerOption
dialogueOptions DogDialogueId =
  [ { label: "pet the dog", action: DialogueWoofAction }
  , { label: "leave conversation", action: EndDialogueAction }
  ]

type GameState =
  { location :: Location
  , activeDialogue :: Maybe DialogueId
  }

type StepResult =
  { state :: GameState
  , reply :: String
  }

initialState :: GameState
initialState =
  { location: houseLocation
  , activeDialogue: Nothing
  }

describeLocation :: GameState -> String
describeLocation { location, activeDialogue } =
  case activeDialogue of
    Nothing -> "You are in the " <> String.toLower location.name <> "."
    Just DogDialogueId -> "You are talking to the dog in the " <> String.toLower location.name <> "."

canMoveTo :: LocationId -> GameState -> Boolean
canMoveTo destination { location } = elem destination location.connectsTo

currentOptions :: GameState -> Array PlayerOption
currentOptions { location, activeDialogue } =
  case activeDialogue of
    Nothing -> locationOptions location
    Just dialogueId -> dialogueOptions dialogueId

optionsText :: GameState -> String
optionsText state =
  intercalate ", "
    (Array.mapWithIndex
      (\index option -> show (index + 1) <> ". " <> option.label)
      (currentOptions state)
    )

applyAction :: OptionAction -> GameState -> StepResult
applyAction action state =
  case action of
    DrinkWaterAction ->
      { state
      , reply: "You drink water."
      }

    MoveToAction destination ->
      if canMoveTo destination state then
        let
          destinationLocation = findLocation destination
        in
          { state:
              { location: destinationLocation
              , activeDialogue: Nothing
              }
          , reply: "You move to " <> destinationLocation.name <> "."
          }
      else
        { state
        , reply: "You cannot move there right now."
        }

    StartDialogueAction DogDialogueId ->
      { state: state { activeDialogue = Just DogDialogueId }
      , reply: "woof!"
      }

    DialogueWoofAction ->
      { state
      , reply: "woof!"
      }

    EndDialogueAction ->
      { state: state { activeDialogue = Nothing }
      , reply: "You step away from the dog."
      }

selectOption :: Int -> GameState -> StepResult
selectOption pickedIndex state =
  case Array.index (currentOptions state) (pickedIndex - 1) of
    Nothing ->
      { state
      , reply: "Invalid option. Available options: " <> optionsText state
      }

    Just selected ->
      applyAction selected.action state

handleChoiceInput :: Int -> GameState -> StepResult
handleChoiceInput = selectOption

handleTextInput :: String -> GameState -> StepResult
handleTextInput _ state =
  { state
  , reply: "Text parsing is disabled. Pick one of the available options instead: " <> optionsText state
  }
