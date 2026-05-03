module Game.Data.Characters.AntiquesDealer where

import Game.API (GameState, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Ids (antiquesDealerDialogueId, townSquareId, dinerId)
import Game.Data.Types (Dialogue, NPC)

antiquesDealerDialogue :: Dialogue
antiquesDealerDialogue =
  { id: antiquesDealerDialogueId
  , name: "Otto"
  , greeting: "I deal in tasteful collectibles, not scandal. Unless scandal raises the resale value."
  , notebookEntry: "Otto: antiques dealer with a habit of buying odd lawn ornaments and pretending not to notice where they came from."
  }

antiquesDealer :: NPC
antiquesDealer =
  { dialogue: antiquesDealerDialogue
  , schedule:
      [ { timeOfDay: Day, locationId: townSquareId }
      , { timeOfDay: Night, locationId: dinerId }
      ]
  }

antiquesDealerRootOptions :: GameState -> Array PlayerOption
antiquesDealerRootOptions _ =
  [ { label: "show your press credentials", action: SpeakAndAdjustTrustAction antiquesDealerDialogueId 0.1 "Press? Then quote me correctly: I run a legitimate antique resale concern." }
  , { label: "ask what he collects", action: SpeakAction "Ceramics, clocks, maritime junk, suspiciously cheerful lawn statuary. Strictly legal acquisitions, of course." }
  , { label: "leave conversation", action: EndDialogueAction }
  ]
