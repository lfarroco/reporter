module Game.Data.Types where

import Data.Maybe (Maybe)
import Game.API (DialogueId, Lead, GameState, LocationId, PlayerOption, StoryOutcome, TimeOfDay)

type Dialogue =
  { id :: DialogueId
  , name :: String
  , greeting :: String
  , notebookEntry :: String
  }

type ScheduleSlot =
  { timeOfDay :: TimeOfDay
  , locationId :: LocationId
  }

type NPC =
  { dialogue :: Dialogue
  , schedule :: Array ScheduleSlot
  }

type DialogueContribution =
  { dialogueId :: DialogueId
  , node :: Maybe String
  , options :: GameState -> Array PlayerOption
  }

type LocationContribution =
  { locationId :: LocationId
  , options :: GameState -> Array PlayerOption
  }

type LocationDescriptionContribution =
  { describe :: GameState -> Maybe String
  }

type RootDialogueContribution =
  { dialogueId :: DialogueId
  , options :: GameState -> Array PlayerOption
  }

type StoryContribution =
  { name :: String
  , leads :: Array Lead
  , outcomes :: Array StoryOutcome
  , dialogueContributions :: Array DialogueContribution
  , starterRootDialogueContributions :: Array RootDialogueContribution
  , rootDialogueContributions :: Array RootDialogueContribution
  , alwaysVisibleLocationContributions :: Array LocationContribution
  , locationContributions :: Array LocationContribution
  , locationDescriptionContributions :: Array LocationDescriptionContribution
  , noticeboardLeads :: Array String
  }