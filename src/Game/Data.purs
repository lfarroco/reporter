module Game.Data where

import Game.API (GameData, GameState, createInitialState)
import Game.Data.Characters (describeDialogue, dialogueGreeting, dialogueOptions, notebookEntryForDialogue)
import Game.Data.Facts (findFact)
import Game.Data.Ids (playerOfficeId)
import Game.Data.Locations (findLocation, locationOptions)

gameData :: GameData
gameData =
  { findLocation
  , findFact
  , locationOptions
  , dialogueOptions
  , describeDialogue
  , dialogueGreeting
  , notebookEntryForDialogue
  }

initialState :: GameState
initialState = createInitialState gameData playerOfficeId
