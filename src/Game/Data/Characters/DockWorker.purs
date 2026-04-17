module Game.Data.Characters.DockWorker where

import Prelude

import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Characters.Trust (currentTrust)
import Game.Data.Items (rustyKeyItemId)
import Game.Data.Ids (dockWorkerDialogueId, marinaId, townSquareId)
import Game.Data.Facts
  ( lateNightCrateMovementFactId
  , mayorCarBeforeDawnFactId
  , mayorInspectsGateFactId
  , unmarkedCratesFactId
  )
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

dockWorkerOptions :: GameState -> Array PlayerOption
dockWorkerOptions state =
  let
    trust = currentTrust state dockWorkerDialogueId

    trustGate =
      if trust >= 0.7 then
        [ { label: "ask who signed for the crates", action: SpeakAndDiscoverFactAction "No manifest listed a sender, but I saw the mayor's car outside the gate before dawn." mayorCarBeforeDawnFactId }
        , { label: "ask for warehouse access", action: SpeakAndGainItemAction "Fine. Take this rusty key, but if anyone asks, you got it from the lock itself." rustyKeyItemId }
        ]
      else
        []
  in
    [ { label: "show your press credentials", action: SpeakAndAdjustTrustAction dockWorkerDialogueId 0.2 "All right, maybe you're serious about this. I'll tell you what I heard if you don't burn me in print." }
    , { label: "ask about last night", action: SpeakAndDiscoverFactAction "After dark I heard chains drag and a truck leave with its lights off. That's not normal unloading." lateNightCrateMovementFactId }
    , { label: "ask about the crates", action: SpeakAndDiscoverFactAction "The crates showed up with no shipping marks. Everyone was told not to ask who signed for them." unmarkedCratesFactId }
    , { label: "ask about the mayor", action: SpeakAndDiscoverFactAction "The mayor started visiting the gate more often this week. He never used to care about dock work." mayorInspectsGateFactId }
    ] <> trustGate <> [ { label: "leave conversation", action: EndDialogueAction } ]