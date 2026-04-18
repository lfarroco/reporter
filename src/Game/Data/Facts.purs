module Game.Data.Facts where

import Game.API (Fact, FactId)
import Data.Maybe (Maybe)
import Game.Data.Stories (compositeFindFact)
import Game.Data.Stories.GnomeTheft as GnomeTheft
import Game.Data.Stories.MarinaSmuggling as MarinaSmuggling
import Game.Data.Stories.MysterySmell as MysterySmell

lateNightCrateMovementFactId :: FactId
lateNightCrateMovementFactId = MarinaSmuggling.lateNightCrateMovementFactId

unmarkedCratesFactId :: FactId
unmarkedCratesFactId = MarinaSmuggling.unmarkedCratesFactId

mayorInspectsGateFactId :: FactId
mayorInspectsGateFactId = MarinaSmuggling.mayorInspectsGateFactId

mayorCarBeforeDawnFactId :: FactId
mayorCarBeforeDawnFactId = MarinaSmuggling.mayorCarBeforeDawnFactId

looseWinchFactId :: FactId
looseWinchFactId = MarinaSmuggling.looseWinchFactId

publicRecordsClaimFactId :: FactId
publicRecordsClaimFactId = MarinaSmuggling.publicRecordsClaimFactId

cratesThroughFencePhotoFactId :: FactId
cratesThroughFencePhotoFactId = MarinaSmuggling.cratesThroughFencePhotoFactId

smellComplaintsFactId :: FactId
smellComplaintsFactId = MysterySmell.smellComplaintsFactId

salGreaseTrapFactId :: FactId
salGreaseTrapFactId = MysterySmell.salGreaseTrapFactId

healthInspectionPostponedFactId :: FactId
healthInspectionPostponedFactId = MysterySmell.healthInspectionPostponedFactId

sewerVentOpenFactId :: FactId
sewerVentOpenFactId = MysterySmell.sewerVentOpenFactId

salBlamesSewerFactId :: FactId
salBlamesSewerFactId = MysterySmell.salBlamesSewerFactId

missingGnomesFactId :: FactId
missingGnomesFactId = GnomeTheft.missingGnomesFactId

wheelbarrowTracksFactId :: FactId
wheelbarrowTracksFactId = GnomeTheft.wheelbarrowTracksFactId

timmySuspiciousFigureFactId :: FactId
timmySuspiciousFigureFactId = GnomeTheft.timmySuspiciousFigureFactId

gnomePhotoFactId :: FactId
gnomePhotoFactId = GnomeTheft.gnomePhotoFactId

findFact :: FactId -> Maybe Fact
findFact = compositeFindFact