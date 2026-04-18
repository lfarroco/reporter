module Game.Data.Characters.Sal where

import Prelude

import Data.Maybe (Maybe(..))
import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Characters.Trust (currentTrust)
import Game.Data.Ids (dinerId, salDialogueId)
import Game.Data.Facts (salGreaseTrapFactId, salBlamesSewerFactId)
import Game.Data.Types (Dialogue, NPC)

salDialogue :: Dialogue
salDialogue =
  { id: salDialogueId
  , name: "Sal"
  , greeting: "Welcome to Sal's! Best eggs in town since 1987. Don't mind the smell, that's character."
  , notebookEntry: "Sal: owner of the local diner. Defensive about kitchen hygiene. Blames everything on the sewer."
  }

sal :: NPC
sal =
  { dialogue: salDialogue
  , schedule:
      [ { timeOfDay: Day, locationId: dinerId }
      ]
  }

salOptions :: GameState -> Array PlayerOption
salOptions state =
  let
    trust = currentTrust state salDialogueId

    trustGate =
      if trust >= 0.6 then
        [ { label: "ask about the grease trap", action: SpeakAndDiscoverFactAction "Look, the grease trap is FINE. It's not 'broken,' it's... seasoned. Six months without service just means it's at peak flavor absorption. That's science." salGreaseTrapFactId } ]
      else
        []

    ipPressureBranch =
      if state.insight >= 2 then
        [ { label: "press Sal on the health inspection (2 IP)", action: SpendIPAndSpeakAction 2 "The inspector came TWICE and both times I was... reorganizing the kitchen. Coincidence! These things happen when you run a tight ship. Which I do. Tightly." } ]
      else
        []
  in
    case state.activeDialogueNode of
      Just "sal-kitchen" ->
        [ { label: "ask about the smell", action: SpeakAndDiscoverFactAction "That smell? That is ONE HUNDRED PERCENT the old sewer system. My kitchen is spotless. Well, mostly spotless. The point is, it's the sewer." salBlamesSewerFactId }
        ] <> trustGate
          <> ipPressureBranch
          <> [ { label: "back to broader questions", action: ClearDialogueNodeAction "Anyway! What else can I get you? Besides health code accusations?" }
             , { label: "leave conversation", action: EndDialogueAction }
             ]

      Just "sal-gossip" ->
        [ { label: "ask what people are saying", action: SpeakAction "Oh, everyone's got theories. Mabel thinks it's the end of civilization. Timmy keeps trying to interview my dishwasher. The mayor hasn't eaten here in weeks, which honestly is suspicious on its own." }
        , { label: "ask about the mayor", action: SpeakAction "The mayor? He used to come in every Tuesday for the meatloaf special. Stopped about a month ago. Said he was 'too busy.' With what, I ask you? Being mayor isn't THAT hard." }
        , { label: "back to broader questions", action: ClearDialogueNodeAction "But what do I know? I just cook eggs." }
        , { label: "leave conversation", action: EndDialogueAction }
        ]

      _ ->
        [ { label: "show your press credentials", action: SpeakAndAdjustTrustAction salDialogueId 0.15 "A reporter! Finally, someone to set the record straight. My diner is NOT the source of anything except excellent food and community spirit." }
        , { label: "ask about the kitchen", action: SetDialogueNodeAction "sal-kitchen" "The kitchen? My kitchen is a TEMPLE. But fine, ask your questions." }
        , { label: "ask for local gossip", action: SetDialogueNodeAction "sal-gossip" "Oh, you want gossip? Pull up a stool. I hear everything in this place." }
        , { label: "leave conversation", action: EndDialogueAction }
        ]
