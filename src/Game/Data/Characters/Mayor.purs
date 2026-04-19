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
  [ { label: "ask what's new in town", action: SpeakAction "Nothing that requires press attention. I run a tight ship." }
  , { label: "leave conversation", action: EndDialogueAction }
  ]