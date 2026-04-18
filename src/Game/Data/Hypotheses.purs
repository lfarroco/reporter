module Game.Data.Hypotheses where

import Game.API (Hypothesis, HypothesisId)
import Game.Data.Stories (allHypotheses)
import Game.Data.Stories.GnomeTheft as GnomeTheft
import Game.Data.Stories.MarinaSmuggling as MarinaSmuggling
import Game.Data.Stories.MysterySmell as MysterySmell

marinaSmugglingHypothesisId :: HypothesisId
marinaSmugglingHypothesisId = MarinaSmuggling.marinaSmugglingHypothesisId

dockWorkerSideOperationHypothesisId :: HypothesisId
dockWorkerSideOperationHypothesisId = MarinaSmuggling.dockWorkerSideOperationHypothesisId

routineMaintenanceHypothesisId :: HypothesisId
routineMaintenanceHypothesisId = MarinaSmuggling.routineMaintenanceHypothesisId

mysterySmellDinerHypothesisId :: HypothesisId
mysterySmellDinerHypothesisId = MysterySmell.mysterySmellDinerHypothesisId

mysterySmellSewerHypothesisId :: HypothesisId
mysterySmellSewerHypothesisId = MysterySmell.mysterySmellSewerHypothesisId

gnomeTheftHypothesisId :: HypothesisId
gnomeTheftHypothesisId = GnomeTheft.gnomeTheftHypothesisId

hypotheses :: Array Hypothesis
hypotheses = allHypotheses