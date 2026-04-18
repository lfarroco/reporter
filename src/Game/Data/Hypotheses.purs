module Game.Data.Hypotheses where

import Game.API (Hypothesis, HypothesisId(..))

marinaSmugglingHypothesisId :: HypothesisId
marinaSmugglingHypothesisId = HypothesisId "marina-smuggling"

dockWorkerSideOperationHypothesisId :: HypothesisId
dockWorkerSideOperationHypothesisId = HypothesisId "dock-worker-side-operation"

routineMaintenanceHypothesisId :: HypothesisId
routineMaintenanceHypothesisId = HypothesisId "routine-maintenance"

mysterySmellDinerHypothesisId :: HypothesisId
mysterySmellDinerHypothesisId = HypothesisId "mystery-smell-diner"

mysterySmellSewerHypothesisId :: HypothesisId
mysterySmellSewerHypothesisId = HypothesisId "mystery-smell-sewer"

gnomeTheftHypothesisId :: HypothesisId
gnomeTheftHypothesisId = HypothesisId "gnome-theft"

hypotheses :: Array Hypothesis
hypotheses =
  [ { id: marinaSmugglingHypothesisId
    , description: "The mayor is smuggling goods through the marina"
    }
  , { id: dockWorkerSideOperationHypothesisId
    , description: "The dock worker is running an unauthorized side operation"
    }
  , { id: routineMaintenanceHypothesisId
    , description: "The noise was routine maintenance"
    }
  , { id: mysterySmellDinerHypothesisId
    , description: "Sal's Diner is the source of the mysterious smell"
    }
  , { id: mysterySmellSewerHypothesisId
    , description: "The old sewer system is causing the mysterious odor"
    }
  , { id: gnomeTheftHypothesisId
    , description: "Someone is systematically stealing garden gnomes from the park"
    }
  ]