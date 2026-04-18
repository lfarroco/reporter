module Game.Data where

import Game.API (GameData, GameState, createInitialState)
import Game.Data.Characters (describeDialogue, dialogueGreeting, notebookEntryForDialogue)
import Game.Data.Ids (playerOfficeId)
import Game.Data.Items (cameraItemId, itemName, pressPassItemId)
import Game.Data.Locations (findLocation)
import Game.Data.Stories (allNoticeboardLeads, allHypotheses, compositeDialogueOptions, compositeFindFact, compositeLocationOptions)

gameData :: GameData
gameData =
  { findLocation
  , findFact: compositeFindFact
  , hypotheses: allHypotheses
  , itemName
  , locationOptions: compositeLocationOptions
  , dialogueOptions: compositeDialogueOptions
  , describeDialogue
  , dialogueGreeting
  , notebookEntryForDialogue
  }

initialState :: GameState
initialState =
  (createInitialState gameData playerOfficeId)
    { inventory = [ cameraItemId, pressPassItemId ]
    , noticeBoard = allNoticeboardLeads
    }
