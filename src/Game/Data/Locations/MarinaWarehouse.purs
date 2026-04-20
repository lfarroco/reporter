module Game.Data.Locations.MarinaWarehouse where

import Game.API (GameState, Location, OptionAction(..), PlayerOption)
import Game.Data.Ids (marinaId, marinaWarehouseId)

marinaWarehouseLocation :: Location
marinaWarehouseLocation =
  { id: marinaWarehouseId
  , name: "Marina Warehouse"
  , connectsTo: [ marinaId ]
  , dayDescription: "Inside the warehouse, the crates are stacked with more care than the dock workers claim. The room smells of salt, paper, and fresh grease."
  , nightDescription: "The warehouse is dim and still. Every crate edge throws a long shadow under the weak security light leaking through the slats."
  }

marinaWarehouseBaseOptions :: GameState -> Array PlayerOption
marinaWarehouseBaseOptions _ =
  [ { label: "↩️ step back onto the marina docks", action: MoveToAction marinaId }
  ]