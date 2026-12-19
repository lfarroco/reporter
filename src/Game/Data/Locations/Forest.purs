module Game.Data.Locations.Forest where

import Prelude

import Data.Array as Array
import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Characters (presentNpcs)
import Game.Data.Ids (forestId, parkId)

forestLocation :: Location
forestLocation =
  { id: forestId
  , name: "Forest"
  , connectsTo: [ parkId ]
  , dayDescription: "Tall pines muffle the noise from town. A narrow footpath winds into a clearing where the brush has been pushed aside."
  , nightDescription: "The footpath narrows under the pines, branches creaking overhead. Ahead, the trees open into a small clearing."
  }

forestBaseOptions :: GameState -> Array PlayerOption
forestBaseOptions state =
  [ { label: "↩️ return to Memorial Park", action: MoveToAction parkId }
  ]
    <> if Array.null (presentNpcs state) then
        []
       else
        [ { label: "👥 people", action: OpenLocationPeopleAction } ]
