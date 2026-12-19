module Game.Data.Locations.PlayerOffice where

import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Ids (playerOfficeId, townSquareId)

playerOfficeLocation :: Location
playerOfficeLocation =
  { id: playerOfficeId
  , name: "Player Office"
  , connectsTo: [ townSquareId ]
  , dayDescription: "A narrow office with a typewriter on the desk and a cot pushed against the back wall."
  , nightDescription: "Only the desk lamp is on. A stack of notes sits beside the typewriter, and the cot in the corner looks inviting."
  }

playerOfficeBaseOptions :: GameState -> Array PlayerOption
playerOfficeBaseOptions _ =
  [ { label: "🚶 head to Town Square", action: MoveToAction townSquareId }
  , { label: "⌨️ use the typewriter", action: OpenStoryBuilderAction }
  , { label: "🛏️ sleep until next shift", action: SleepAction }
  , { label: "☕ make office coffee", action: CoffeeBreakAction }
  , { label: "⏳ wait", action: OpenWaitMenuAction }
  ]
