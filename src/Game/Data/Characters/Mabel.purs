module Game.Data.Characters.Mabel where

import Prelude

import Data.Maybe (Maybe(..))
import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Characters.Trust (currentTrust)
import Game.Data.Ids (mabelDialogueId, parkId, townSquareId)
import Game.Data.Facts (smellComplaintsFactId, missingGnomesFactId)
import Game.Data.Types (Dialogue, NPC)

mabelDialogue :: Dialogue
mabelDialogue =
  { id: mabelDialogueId
  , name: "Mabel"
  , greeting: "Oh good, the press. I've been waiting for someone to take this seriously. In forty-seven years I have NEVER seen this town in such a state."
  , notebookEntry: "Mabel: elderly resident, 47-year local. Has strong opinions about everything and is not shy about sharing them."
  }

mabel :: NPC
mabel =
  { dialogue: mabelDialogue
  , schedule:
      [ { timeOfDay: Day, locationId: parkId }
      , { timeOfDay: Night, locationId: townSquareId }
      ]
  }

mabelOptions :: GameState -> Array PlayerOption
mabelOptions state =
  let
    trust = currentTrust state mabelDialogueId

    trustGate =
      if trust >= 0.6 then
        [ { label: "ask about the missing gnomes", action: SpeakAndDiscoverFactAction "Three gnomes. GONE. Gerald, Beatrice, and Little Felipe. They were the heart and soul of this park. I've filed a police report, but Officer Dan just laughed. LAUGHED. This is a crime against whimsy and I will NOT rest until justice is served." missingGnomesFactId } ]
      else
        []
  in
    case state.activeDialogueNode of
      Just "mabel-smell" ->
        [ { label: "ask about the smell", action: SpeakAndDiscoverFactAction "The SMELL. Don't get me started. Actually, do get me started. It's been three weeks. Three weeks of breathing through my mouth. I've written fourteen letters to the council. Fourteen! It's an assault on decency is what it is." smellComplaintsFactId }
        , { label: "ask who she thinks is responsible", action: SpeakAction "Well, I'm not one to point fingers, but have you BEEN to Sal's kitchen? I ordered the meatloaf once in 2019 and I'm still recovering. Emotionally and digestively." }
        , { label: "back to broader questions", action: ClearDialogueNodeAction "Hmph. What else do you want to know? I know EVERYTHING that happens in this town." }
        , { label: "leave conversation", action: EndDialogueAction }
        ]

      Just "mabel-gnomes" ->
        trustGate
          <> [ { label: "ask about the park", action: SpeakAction "This park used to be the jewel of the community. Now look at it. Empty pedestals everywhere. It's like a tiny crime scene. A TINY crime scene!" }
             , { label: "ask if she saw anything suspicious", action: SpeakAction "I go to bed at 8:30 sharp. But I heard wheelbarrow sounds at 3 AM last Tuesday. A WHEELBARROW. In the NIGHT. Who uses a wheelbarrow at 3 AM unless they're up to no good?" }
             , { label: "back to broader questions", action: ClearDialogueNodeAction "There's more to this town than gnomes, unfortunately." }
             , { label: "leave conversation", action: EndDialogueAction }
             ]

      _ ->
        [ { label: "show your press credentials", action: SpeakAndAdjustTrustAction mabelDialogueId 0.2 "A REAL journalist! Finally! I've been trying to get the school newspaper to cover this but that Timmy boy keeps getting distracted by squirrels." }
        , { label: "ask about the mysterious smell", action: SetDialogueNodeAction "mabel-smell" "THE SMELL. Yes. Let me tell you about THE SMELL." }
        , { label: "ask about the garden gnomes", action: SetDialogueNodeAction "mabel-gnomes" "The gnomes! Oh, the poor gnomes. Sit down, this is going to take a while." }
        , { label: "leave conversation", action: EndDialogueAction }
        ]
