module Game.Data.Characters.Timmy where

import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Ids (timmyDialogueId, townSquareId, parkId)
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

timmyRootOptions :: GameState -> Array PlayerOption
timmyRootOptions _ =
  [ { label: "introduce yourself", action: SpeakAndAdjustTrustAction timmyDialogueId 0.15 "You work for an ACTUAL newspaper? That's so cool! I mean, I'm also basically a professional journalist but on a slightly smaller scale. Can we be colleagues? I've never had a colleague before." }
  , { label: "ask for tips", action: SetDialogueNodeAction "timmy-tips" "Oh, I've got TIPS. I've got so many tips. Let me check my notebook. It's mostly drawings but there are tips in there too." }
  , { label: "ask about the gnome theft", action: SetDialogueNodeAction "timmy-gnomes" "THE GNOMES! Finally someone is taking this case as seriously as I am. I've been on this since day one. Well, day three. I was sick on days one and two." }
  , { label: "leave conversation", action: EndDialogueAction }
  ]
