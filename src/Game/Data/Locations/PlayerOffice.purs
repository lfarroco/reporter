module Game.Data.Locations.PlayerOffice where

import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Ids (playerOfficeId, townSquareId)

playerOfficeLocation :: Location
playerOfficeLocation =
  { id: playerOfficeId
  , name: "Player Office"
  , connectsTo: [ townSquareId ]
  , dayDescription: "Your office is cramped but functional. A typewriter sits on the desk beside a narrow cot."
  , nightDescription: "The office is lit by a tired desk lamp. The bed looks more tempting than the stack of notes beside the typewriter."
  }

playerOfficeBaseOptions :: GameState -> Array PlayerOption
playerOfficeBaseOptions _ =
  [ { label: "🚶 head to Town Square", action: MoveToAction townSquareId }
  , { label: "⌨️ use the typewriter", action: OpenStoryBuilderAction }
  , { label: "🛏️ sleep until next shift", action: SleepAction }
  , { label: "☕ make office coffee", action: CoffeeBreakAction }
  , { label: "⏳ wait", action: OpenWaitMenuAction }
  ]
