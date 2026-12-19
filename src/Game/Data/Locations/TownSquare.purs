module Game.Data.Locations.TownSquare where

import Prelude

import Data.Array as Array
import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Characters (presentNpcs)
import Game.Data.Ids (dinerId, parkId, playerOfficeId, townSquareId)

townSquareLocation :: Location
townSquareLocation =
  { id: townSquareId
  , name: "Town Square"
  , connectsTo: [ playerOfficeId, dinerId, parkId ]
  , dayDescription: "The square is busy enough to hide a rumor in plain sight. The public notice board faces the crossroads near your office. Sal's Diner sits on the corner, and the path to Memorial Park winds off to the right."
  , nightDescription: "The square empties out after dark. The notice board creaks in the wind, and the streetlamp throws long shadows across the bench."
  }

townSquareBaseOptions :: GameState -> Array PlayerOption
townSquareBaseOptions state =
  [ { label: "🏢 return to Player Office", action: MoveToAction playerOfficeId }
  , { label: "🍽️ visit Sal's Diner", action: MoveToAction dinerId }
  , { label: "🌳 walk to Memorial Park", action: MoveToAction parkId }
  , { label: "📰 read notice board", action: ReadNoticeBoardAction }
  ]
    <> if Array.null (presentNpcs state) then
        []
       else
        [ { label: "👥 people", action: OpenLocationPeopleAction } ]
