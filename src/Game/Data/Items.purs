module Game.Data.Items where

import Prelude

import Game.API (ItemId(..))

cameraItemId :: ItemId
cameraItemId = ItemId "camera"

rustyKeyItemId :: ItemId
rustyKeyItemId = ItemId "rusty-key"

pressPassItemId :: ItemId
pressPassItemId = ItemId "press-pass"

itemName :: ItemId -> String
itemName itemId
  | itemId == cameraItemId = "Reporter's Camera"
  | itemId == rustyKeyItemId = "Rusty Key"
  | itemId == pressPassItemId = "Press Pass"
  | otherwise = "Unknown Item"