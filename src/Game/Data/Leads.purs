module Game.Data.Leads where

import Game.API (Lead, LeadId)
import Data.Maybe (Maybe)
import Game.Data.Stories (compositeFindLead)
import Game.Data.Stories.GnomeTheft as GnomeTheft
import Game.Data.Stories.MarinaSmuggling as MarinaSmuggling
import Game.Data.Stories.MysterySmell as MysterySmell

lateNightCrateMovementLeadId :: LeadId
lateNightCrateMovementLeadId = MarinaSmuggling.lateNightCrateMovementLeadId

unmarkedCratesLeadId :: LeadId
unmarkedCratesLeadId = MarinaSmuggling.unmarkedCratesLeadId

mayorInspectsGateLeadId :: LeadId
mayorInspectsGateLeadId = MarinaSmuggling.mayorInspectsGateLeadId

mayorCarBeforeDawnLeadId :: LeadId
mayorCarBeforeDawnLeadId = MarinaSmuggling.mayorCarBeforeDawnLeadId

looseWinchLeadId :: LeadId
looseWinchLeadId = MarinaSmuggling.looseWinchLeadId

publicRecordsClaimLeadId :: LeadId
publicRecordsClaimLeadId = MarinaSmuggling.publicRecordsClaimLeadId

cratesThroughFencePhotoLeadId :: LeadId
cratesThroughFencePhotoLeadId = MarinaSmuggling.cratesThroughFencePhotoLeadId

smellComplaintsLeadId :: LeadId
smellComplaintsLeadId = MysterySmell.smellComplaintsLeadId

salGreaseTrapLeadId :: LeadId
salGreaseTrapLeadId = MysterySmell.salGreaseTrapLeadId

healthInspectionPostponedLeadId :: LeadId
healthInspectionPostponedLeadId = MysterySmell.healthInspectionPostponedLeadId

sewerVentOpenLeadId :: LeadId
sewerVentOpenLeadId = MysterySmell.sewerVentOpenLeadId

salBlamesSewerLeadId :: LeadId
salBlamesSewerLeadId = MysterySmell.salBlamesSewerLeadId

missingGnomesLeadId :: LeadId
missingGnomesLeadId = GnomeTheft.missingGnomesLeadId

wheelbarrowTracksLeadId :: LeadId
wheelbarrowTracksLeadId = GnomeTheft.wheelbarrowTracksLeadId

timmySuspiciousFigureLeadId :: LeadId
timmySuspiciousFigureLeadId = GnomeTheft.timmySuspiciousFigureLeadId

gnomePhotoLeadId :: LeadId
gnomePhotoLeadId = GnomeTheft.gnomePhotoLeadId

findLead :: LeadId -> Maybe Lead
findLead = compositeFindLead