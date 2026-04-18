module Game.Data.Characters.DockWorker where

import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Ids (dockWorkerDialogueId, marinaId, townSquareId)
import Game.Data.Types (Dialogue, NPC)

dockWorkerDialogue :: Dialogue
dockWorkerDialogue =
  { id: dockWorkerDialogueId
  , name: "dock worker"
  , greeting: "You looking into the marina noise too? I heard the crates shift long after sunset."
  , notebookEntry: "Dock Worker: works the marina by day and keeps an eye on late-night crate movement."
  }

dockWorker :: NPC
dockWorker =
  { dialogue: dockWorkerDialogue
  , schedule:
      [ { timeOfDay: Day, locationId: marinaId }
      , { timeOfDay: Night, locationId: townSquareId }
      ]
  }

dockWorkerRootOptions :: GameState -> Array PlayerOption
dockWorkerRootOptions _ =
  [ { label: "show your press credentials", action: SpeakAndAdjustTrustAction dockWorkerDialogueId 0.2 "All right, maybe you're serious about this. I'll tell you what I heard if you don't burn me in print." }
  , { label: "dig into marina operations", action: SetDialogueNodeAction "dockworker-marina" "Keep it focused then. Ask me about the docks." }
  , { label: "dig into mayor involvement", action: SetDialogueNodeAction "dockworker-mayor" "Careful with that line. I'll answer what I can." }
  , { label: "leave conversation", action: EndDialogueAction }
  ]