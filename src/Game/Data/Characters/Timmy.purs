module Game.Data.Characters.Timmy where

import Prelude

import Data.Maybe (Maybe(..))
import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Characters.Trust (currentTrust)
import Game.Data.Ids (timmyDialogueId, townSquareId, parkId)
import Game.Data.Facts (healthInspectionPostponedFactId, timmySuspiciousFigureFactId)
import Game.Data.Types (Dialogue, NPC)

timmyDialogue :: Dialogue
timmyDialogue =
  { id: timmyDialogueId
  , name: "Timmy"
  , greeting: "Oh wow, a REAL reporter! I'm Timmy, editor-in-chief of the Lincoln Elementary Gazette. Circulation: 23. Well, 22. Mrs. Patterson cancelled her subscription after the cafeteria exposé."
  , notebookEntry: "Timmy: kid reporter from the school newspaper. Enthusiastic. Questionable sources (mostly his mom)."
  }

timmy :: NPC
timmy =
  { dialogue: timmyDialogue
  , schedule:
      [ { timeOfDay: Day, locationId: townSquareId }
      , { timeOfDay: Night, locationId: parkId }
      ]
  }

timmyOptions :: GameState -> Array PlayerOption
timmyOptions state =
  let
    trust = currentTrust state timmyDialogueId

    trustGate =
      if trust >= 0.5 then
        [ { label: "ask about the diner health inspection", action: SpeakAndDiscoverFactAction "Okay so my source — and I can't reveal who it is but it's my mom — says the health inspector tried to visit Sal's TWICE and both times Sal said he was 'closed for renovations.' There were customers inside both times." healthInspectionPostponedFactId } ]
      else
        []
  in
    case state.activeDialogueNode of
      Just "timmy-tips" ->
        trustGate
          <> [ { label: "ask about the smell", action: SpeakAction "I've been investigating the smell for my column 'Timmy's Hot Takes.' Current theory: it's either Sal's kitchen or an ancient evil awakening beneath the town. I'm leaning toward the ancient evil but my editor — that's also me — thinks it's less likely." }
             , { label: "ask about the marina", action: SpeakAction "The marina? Oh yeah, something weird is going on there. I tried to investigate but the dock worker told me to 'go do my homework.' Which, fair, I was behind on fractions." }
             , { label: "back to broader questions", action: ClearDialogueNodeAction "I've got more scoops if you need them. Metaphorical scoops. And also literal scoops, I have ice cream." }
             , { label: "leave conversation", action: EndDialogueAction }
             ]

      Just "timmy-gnomes" ->
        [ { label: "ask what he saw at the park", action: SpeakAndDiscoverFactAction "Okay so I was doing late-night surveillance — my mom thinks I'm at astronomy club — and I SAW someone. Trenchcoat. Wheelbarrow. Something lumpy in it. I couldn't see their face but they were definitely up to something. My journalistic instincts were TINGLING." timmySuspiciousFigureFactId }
        , { label: "ask about his investigation", action: SpeakAction "I've been building a case. I call it 'Operation: Gnome Alone.' I have a suspect board in my room with yarn connecting things. My mom says it's 'concerning' but she doesn't understand investigative journalism." }
        , { label: "back to broader questions", action: ClearDialogueNodeAction "The gnome story is going to be HUGE. Front page of the Gazette for sure." }
        , { label: "leave conversation", action: EndDialogueAction }
        ]

      _ ->
        [ { label: "introduce yourself", action: SpeakAndAdjustTrustAction timmyDialogueId 0.15 "You work for an ACTUAL newspaper? That's so cool! I mean, I'm also basically a professional journalist but on a slightly smaller scale. Can we be colleagues? I've never had a colleague before." }
        , { label: "ask for tips", action: SetDialogueNodeAction "timmy-tips" "Oh, I've got TIPS. I've got so many tips. Let me check my notebook. It's mostly drawings but there are tips in there too." }
        , { label: "ask about the gnome theft", action: SetDialogueNodeAction "timmy-gnomes" "THE GNOMES! Finally someone is taking this case as seriously as I am. I've been on this since day one. Well, day three. I was sick on days one and two." }
        , { label: "leave conversation", action: EndDialogueAction }
        ]
