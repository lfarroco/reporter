module Game.Data.Characters.Mayor where

import Prelude

import Data.Maybe (Maybe(..))
import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..), credibilityGate)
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

mayorOptions :: GameState -> Array PlayerOption
mayorOptions state =
  let
    credGatedOption =
      if credibilityGate 0.7 state then
        [ { label: "cite your published record", action: SpeakAndAdjustTrustAction mayorDialogueId 0.15 "Impressive record. I'll admit the winch story may have been... an oversimplification." } ]
      else
        []
  in
  case state.activeDialogueNode of
    Just "mayor-marina" ->
      [ { label: "ask about the marina", action: SpeakAction "Routine inspections keep this town solvent. That is the only story there." }
      , { label: "ask about the noise complaint", action: SpeakAndDiscoverFactAction "A loose winch, nothing more. I would hate to see gossip dressed up as reporting." looseWinchFactId }
      ] <> credGatedOption
        <> [ { label: "back to broader questions", action: ClearDialogueNodeAction "Then ask your next question." }
           , { label: "leave conversation", action: EndDialogueAction }
           ]

    Just "mayor-records" ->
      [ { label: "ask about public records", action: SpeakAndDiscoverFactAction "My office keeps orderly books. If you need a statement, ask through the proper channel." publicRecordsClaimFactId }
      , { label: "press for immediate access", action: SpeakAction "You can file a formal request. My office does not run on rumors." }
      , { label: "back to broader questions", action: ClearDialogueNodeAction "Very well. Continue." }
      , { label: "leave conversation", action: EndDialogueAction }
      ]

    _ ->
      [ { label: "question marina operations", action: SetDialogueNodeAction "mayor-marina" "If this is about the marina, keep your questions precise." }
      , { label: "question office records", action: SetDialogueNodeAction "mayor-records" "Records are handled through proper channels. Ask directly if you must." }
      , { label: "leave conversation", action: EndDialogueAction }
      ]