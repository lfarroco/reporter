module Game.Data where

import Game.API (GameData, GameState, createInitialState)
import Game.Data.Characters (describeDialogue, dialogueGreeting, dialogueOptions, notebookEntryForDialogue)
import Game.Data.Facts (findFact)
import Game.Data.Hypotheses (hypotheses)
import Game.Data.Ids (playerOfficeId)
import Game.Data.Items (cameraItemId, itemName, pressPassItemId)
import Game.Data.Locations (findLocation, locationOptions)

gameData :: GameData
gameData =
  { findLocation
  , findFact
  , hypotheses
  , itemName
  , locationOptions
  , dialogueOptions
  , describeDialogue
  , dialogueGreeting
  , notebookEntryForDialogue
  }

initialState :: GameState
initialState =
  (createInitialState gameData playerOfficeId)
    { inventory = [ cameraItemId, pressPassItemId ]
    , noticeBoard =
        [ "Lead: Noise complaint at the marina last night."
        , "Lead: Residents report mysterious smell near Town Square."
        , "Lead: Garden gnomes reported missing from Memorial Park."
        ]
    }
