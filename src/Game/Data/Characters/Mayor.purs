module Game.Data.Characters.Mayor where

import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Ids (mayorDialogueId, mayorOfficeId)
import Game.Data.Types (Dialogue, NPC)

mayorDialogue :: Dialogue
mayorDialogue =
  { id: mayorDialogueId
  , name: "mayor"
  , greeting: "If this is about the marina, I expect you to report carefully."
  , notebookEntry: "Mayor: defensive about marina questions and eager to control the official version of events."
  }

mayor :: NPC
mayor =
  { dialogue: mayorDialogue
  , schedule:
      [ { timeOfDay: Day, locationId: mayorOfficeId }
      ]
  }

mayorRootOptions :: GameState -> Array PlayerOption
mayorRootOptions _ =
  [ { label: "question marina operations", action: SetDialogueNodeAction "mayor-marina" "If this is about the marina, keep your questions precise." }
  , { label: "question office records", action: SetDialogueNodeAction "mayor-records" "Records are handled through proper channels. Ask directly if you must." }
  , { label: "leave conversation", action: EndDialogueAction }
  ]