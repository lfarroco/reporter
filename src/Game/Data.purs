module Game.Data where

import Prelude

import Game.API (GameData, GameState, createInitialState)
import Game.Data.Characters (describeDialogue, dialogueGreeting, locationPeopleOptions, notebookEntryForDialogue)
import Game.Data.Ids (playerOfficeId)
import Game.Data.Items (cameraItemId, itemName, pressPassItemId)
import Game.Data.Locations (findLocation)
import Game.Data.Stories (allNoticeboardLeads, allHypotheses, allStories, compositeDialogueOptions, compositeFindLead, compositeLocationDescription, compositeLocationOptions, compositeLocationSecrets)

gameData :: GameData
gameData =
  { findLocation
  , findLead: compositeFindLead
  , hypotheses: allHypotheses
  , stories: map (\s -> { name: s.name, leadIds: map _.id s.leads }) allStories
  , itemName
  , describeLocationFlavor: compositeLocationDescription
  , locationOptions: compositeLocationOptions
  , locationSecrets: compositeLocationSecrets
  , locationPeopleOptions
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
