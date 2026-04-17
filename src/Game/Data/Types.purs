module Game.Data.Types where

import Game.API (DialogueId, LocationId, TimeOfDay)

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