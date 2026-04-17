module Game.Data.Characters.Mayor where

import Game.API (OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Facts (looseWinchFactId, publicRecordsClaimFactId)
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

mayorOptions :: Array PlayerOption
mayorOptions =
  [ { label: "ask about the marina", action: SpeakAction "Routine inspections keep this town solvent. That is the only story there." }
  , { label: "ask about the noise complaint", action: SpeakAndDiscoverFactAction "A loose winch, nothing more. I would hate to see gossip dressed up as reporting." looseWinchFactId }
  , { label: "ask about public records", action: SpeakAndDiscoverFactAction "My office keeps orderly books. If you need a statement, ask through the proper channel." publicRecordsClaimFactId }
  , { label: "leave conversation", action: EndDialogueAction }
  ]