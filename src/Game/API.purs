module Game.API where

import Prelude

import Data.Either (Either(..))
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

data Command
  = DrinkWater
  | ExitHome
  | EnterHome
  | TalkToDog

derive instance eqCommand :: Eq Command

instance showCommand :: Show Command where
  show = commandLabel

commandLabel :: Command -> String
commandLabel DrinkWater = "drink water"
commandLabel ExitHome = "exit"
commandLabel EnterHome = "enter home"
commandLabel TalkToDog = "talk to dog"

type GameState =
  { location :: Location
  }

type StepResult =
  { state :: GameState
  , reply :: String
  }

initialState :: GameState
initialState =
  { location: houseLocation
  }

describeLocation :: GameState -> String
describeLocation { location } =
  "You are in the " <> String.toLower location.name <> "."

canMoveTo :: LocationId -> GameState -> Boolean
canMoveTo destination { location } = elem destination location.connectsTo

availableCommands :: GameState -> Array Command
availableCommands state =
  let
    drinkCommand =
      if state.location.id == HouseId then [ DrinkWater ] else []

    exitCommand =
      if canMoveTo MainStreetId state then [ ExitHome ] else []

    enterCommand =
      if canMoveTo HouseId state then [ EnterHome ] else []

    dogCommand =
      if state.location.id == MainStreetId then [ TalkToDog ] else []
  in
    drinkCommand <> exitCommand <> enterCommand <> dogCommand

availableCommandsText :: GameState -> String
availableCommandsText state =
  intercalate ", " (map commandLabel (availableCommands state))

isCommandAvailable :: Command -> GameState -> Boolean
isCommandAvailable command state =
  elem command (availableCommands state)

step :: Command -> GameState -> Either String StepResult
step command state =
  if not (isCommandAvailable command state) then
    Left "You cannot do that here."
  else
    case command of
      DrinkWater ->
        Right
          { state
          , reply: "You drink water."
          }

      ExitHome ->
        Right
          { state: { location: findLocation MainStreetId }
          , reply: "You exit your home and walk into the main street."
          }

      EnterHome ->
        Right
          { state: { location: findLocation HouseId }
          , reply: "You enter your home."
          }

      TalkToDog ->
        Right
          { state
          , reply: "woof!"
          }

parseCommand :: String -> Maybe Command
parseCommand input =
  case String.toLower (String.trim input) of
    "drink water" -> Just DrinkWater
    "drink" -> Just DrinkWater
    "exit" -> Just ExitHome
    "enter home" -> Just EnterHome
    "enter" -> Just EnterHome
    "talk to dog" -> Just TalkToDog
    "talk dog" -> Just TalkToDog
    "dog" -> Just TalkToDog
    _ -> Nothing

handleTextInput :: String -> GameState -> StepResult
handleTextInput input state =
  case parseCommand input of
    Nothing ->
      { state
      , reply: "Unknown command. Available commands: " <> availableCommandsText state
      }

    Just command ->
      case step command state of
        Left reason ->
          { state
          , reply: reason <> " Available commands: " <> availableCommandsText state
          }

        Right result ->
          result
