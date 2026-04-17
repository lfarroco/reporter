module Game.Data.Ids where

import Game.API (DialogueId(..), LocationId(..))

playerOfficeId :: LocationId
playerOfficeId = LocationId "player-office"

townSquareId :: LocationId
townSquareId = LocationId "town-square"

marinaId :: LocationId
marinaId = LocationId "marina"

mayorOfficeId :: LocationId
mayorOfficeId = LocationId "mayor-office"

dockWorkerDialogueId :: DialogueId
dockWorkerDialogueId = DialogueId "dock-worker"

mayorDialogueId :: DialogueId
mayorDialogueId = DialogueId "mayor"