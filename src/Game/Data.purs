module Game.Data where

import Prelude

import Data.Maybe (Maybe(..))
import Game.API
  ( DialogueId(..)
  , GameData
  , GameState
  , Location
  , LocationId(..)
  , OptionAction(..)
  , PlayerOption
  , createInitialState
  )

type Dialogue =
  { id :: DialogueId
  , name :: String
  , greeting :: String
  , notebookEntry :: String
  }

houseId :: LocationId
houseId = LocationId "house"

mainStreetId :: LocationId
mainStreetId = LocationId "main-street"

dogDialogueId :: DialogueId
dogDialogueId = DialogueId "dog"

residentDialogueId :: DialogueId
residentDialogueId = DialogueId "resident"

houseLocation :: Location
houseLocation =
  { id: houseId
  , name: "House"
  , connectsTo: [ mainStreetId ]
  }

mainStreetLocation :: Location
mainStreetLocation =
  { id: mainStreetId
  , name: "Main Street"
  , connectsTo: [ houseId ]
  }

findLocation :: LocationId -> Maybe Location
findLocation locationId
  | locationId == houseId = Just houseLocation
  | locationId == mainStreetId = Just mainStreetLocation
  | otherwise = Nothing

dogDialogue :: Dialogue
dogDialogue =
  { id: dogDialogueId
  , name: "dog"
  , greeting: "woof!"
  , notebookEntry: "Dog: lives on Main Street and replies 'woof!'"
  }

residentDialogue :: Dialogue
residentDialogue =
  { id: residentDialogueId
  , name: "resident"
  , greeting: "good morning"
  , notebookEntry: "Resident: heard a loud noise near the square this morning."
  }

findDialogue :: DialogueId -> Maybe Dialogue
findDialogue dialogueId
  | dialogueId == dogDialogueId = Just dogDialogue
  | dialogueId == residentDialogueId = Just residentDialogue
  | otherwise = Nothing

locationOptions :: LocationId -> Array PlayerOption
locationOptions locationId
  | locationId == houseId =
      [ { label: "drink water", action: DrinkWaterAction }
      , { label: "exit to Main Street", action: MoveToAction mainStreetId }
      ]
  | locationId == mainStreetId =
      [ { label: "enter home", action: MoveToAction houseId }
      , { label: "talk to dog", action: StartDialogueAction dogDialogueId }
      , { label: "interview resident", action: StartDialogueAction residentDialogueId }
      ]
  | otherwise = []

dialogueOptions :: DialogueId -> Array PlayerOption
dialogueOptions dialogueId
  | dialogueId == dogDialogueId =
      [ { label: "pet the dog", action: SpeakAction "woof!" }
      , { label: "leave conversation", action: EndDialogueAction }
      ]
  | dialogueId == residentDialogueId =
      [ { label: "ask about this morning", action: SpeakAction "I heard a loud noise near the square this morning." }
      , { label: "ask about the neighborhood", action: SpeakAction "People are friendly here, but everyone is a bit tense today." }
      , { label: "ask for name", action: SpeakAction "My name is Paulo." }
      , { label: "leave conversation", action: EndDialogueAction }
      ]
  | otherwise = []

describeDialogue :: DialogueId -> String
describeDialogue dialogueId =
  case findDialogue dialogueId of
    Just dialogue -> dialogue.name
    Nothing -> "someone"

dialogueGreeting :: DialogueId -> String
dialogueGreeting dialogueId =
  case findDialogue dialogueId of
    Just dialogue -> dialogue.greeting
    Nothing -> "..."

notebookEntryForDialogue :: DialogueId -> String
notebookEntryForDialogue dialogueId =
  case findDialogue dialogueId of
    Just dialogue -> dialogue.notebookEntry
    Nothing -> "Unknown person"

gameData :: GameData
gameData =
  { findLocation
  , locationOptions
  , dialogueOptions
  , describeDialogue
  , dialogueGreeting
  , notebookEntryForDialogue
  }

initialState :: GameState
initialState = createInitialState gameData houseId
