module Game.Data.Types where

import Data.Maybe (Maybe)
import Game.API (DialogueId, Fact, GameState, Hypothesis, LocationId, PlayerOption, TimeOfDay)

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

type RootDialogueContribution =
  { dialogueId :: DialogueId
  , options :: GameState -> Array PlayerOption
  }

type StoryContribution =
  { hypotheses :: Array Hypothesis
  , facts :: Array Fact
  , dialogueContributions :: Array DialogueContribution
  , rootDialogueContributions :: Array RootDialogueContribution
  , locationContributions :: Array LocationContribution
  , noticeboardLeads :: Array String
  }