module Game.Data.Ids where

import Game.API (DialogueId(..), LocationId(..))

playerOfficeId :: LocationId
playerOfficeId = LocationId "player-office"

townSquareId :: LocationId
townSquareId = LocationId "town-square"

mayorOfficeId :: LocationId
mayorOfficeId = LocationId "mayor-office"

dinerId :: LocationId
dinerId = LocationId "diner"

parkId :: LocationId
parkId = LocationId "park"

forestId :: LocationId
forestId = LocationId "forest"

mayorDialogueId :: DialogueId
mayorDialogueId = DialogueId "mayor"

salDialogueId :: DialogueId
salDialogueId = DialogueId "sal"

mabelDialogueId :: DialogueId
mabelDialogueId = DialogueId "mabel"

timmyDialogueId :: DialogueId
timmyDialogueId = DialogueId "timmy"

groundskeeperDialogueId :: DialogueId
groundskeeperDialogueId = DialogueId "groundskeeper"