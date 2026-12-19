module Game.Data.Locations.Diner where

import Prelude

import Data.Array as Array
import Game.API (GameState, Location, OptionAction(..), PlayerOption, TimeOfDay(..))
import Game.Data.Characters (presentNpcs)
import Game.Data.Ids (dinerId, townSquareId)

dinerLocation :: Location
dinerLocation =
  { id: dinerId
  , name: "Sal's Diner"
  , connectsTo: [ townSquareId ]
  , dayDescription: "The diner smells like burnt coffee and years of fryer grease. A handwritten sign reads 'VOTED BEST EGGS 1987.' A two-year-old wall calendar hangs crookedly over the health inspection certificate."
  , nightDescription: "The diner is closed, and the neon 'OPEN' sign flickers in the dark window."
  }

dinerBaseOptions :: GameState -> Array PlayerOption
dinerBaseOptions state =
  [ { label: "↩️ head back to Town Square", action: MoveToAction townSquareId }
  , { label: "⏳ wait 30 minutes", action: WaitAction 30 }
  ]
    <> (if state.timeOfDay == Day then
          [ { label: "☕ order diner coffee", action: CoffeeBreakAction } ]
        else
          [])
    <> (if Array.null (presentNpcs state) then
          []
        else
          [ { label: "👥 people", action: OpenLocationPeopleAction } ])
