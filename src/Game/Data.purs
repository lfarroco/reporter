module Game.Data where

import Prelude

import Data.Array as Array
import Game.API (GameData, GameState, createInitialStateWithSeed)
import Game.Data.Characters (describeDialogue, dialogueGreeting, locationPeopleOptions, notebookEntryForDialogue)
import Game.Data.Ids (playerOfficeId)
import Game.Data.Items (cameraItemId, itemName, pressPassItemId)
import Game.Data.Locations (findLocation)
import Game.Data.Stories (allNoticeboardLeads, allStories, compositeDialogueOptions, compositeFindLead, compositeLocationDescription, compositeLocationOptions, compositeLocationSecrets)

gameData :: GameData
gameData =
  { findLocation
  , findLead: compositeFindLead
  , stories: map
      ( \s ->
          { name: s.name
          , leadIds: map _.id s.leads <> Array.concatMap (\o -> map _.id o.specificLeads) s.outcomes
          , outcomes: s.outcomes
          }
      )
      allStories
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

initialStateWithSeed :: Int -> GameState
initialStateWithSeed seed =
  (createInitialStateWithSeed seed gameData playerOfficeId)
    { inventory = [ cameraItemId, pressPassItemId ]
    , noticeBoard = allNoticeboardLeads
    }

initialState :: GameState
initialState = initialStateWithSeed 17
