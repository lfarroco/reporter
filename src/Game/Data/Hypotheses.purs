module Game.Data.Hypotheses where

import Game.API (Hypothesis, HypothesisId(..))

marinaSmugglingHypothesisId :: HypothesisId
marinaSmugglingHypothesisId = HypothesisId "marina-smuggling"

dockWorkerSideOperationHypothesisId :: HypothesisId
dockWorkerSideOperationHypothesisId = HypothesisId "dock-worker-side-operation"

routineMaintenanceHypothesisId :: HypothesisId
routineMaintenanceHypothesisId = HypothesisId "routine-maintenance"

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
  ]