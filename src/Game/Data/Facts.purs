module Game.Data.Facts where

import Prelude

import Data.Maybe (Maybe(..))
import Game.API (Fact, FactId(..), FactType(..), StoryDimension(..), Support(..))
import Game.Data.Hypotheses (marinaSmugglingHypothesisId, routineMaintenanceHypothesisId)
import Game.Data.Ids (dockWorkerDialogueId, mayorDialogueId)

lateNightCrateMovementFactId :: FactId
lateNightCrateMovementFactId = FactId "late-night-crate-movement"

unmarkedCratesFactId :: FactId
unmarkedCratesFactId = FactId "unmarked-crates"

mayorInspectsGateFactId :: FactId
mayorInspectsGateFactId = FactId "mayor-inspects-gate"

mayorCarBeforeDawnFactId :: FactId
mayorCarBeforeDawnFactId = FactId "mayor-car-before-dawn"

looseWinchFactId :: FactId
looseWinchFactId = FactId "loose-winch"

publicRecordsClaimFactId :: FactId
publicRecordsClaimFactId = FactId "public-records-claim"

cratesThroughFencePhotoFactId :: FactId
cratesThroughFencePhotoFactId = FactId "crates-through-fence-photo"

lateNightCrateMovementFact :: Fact
lateNightCrateMovementFact =
  { id: lateNightCrateMovementFactId
  , description: "The dock worker heard chains drag and a truck leave the marina after dark with its lights off."
  , factType: InterviewFact
  , reliability: 0.8
  , falseLead: false
  , restricted: false
  , source: "Dock Worker"
  , sourceDialogueId: Just dockWorkerDialogueId
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , dimensions: [ WhoDimension, WhatDimension, WhenDimension, WhereDimension ]
  , supportsOrRefutes: Supports
  }

unmarkedCratesFact :: Fact
unmarkedCratesFact =
  { id: unmarkedCratesFactId
  , description: "Unmarked crates arrived at the marina, and workers were told not to ask who signed for them."
  , factType: InterviewFact
  , reliability: 0.75
  , falseLead: false
  , restricted: false
  , source: "Dock Worker"
  , sourceDialogueId: Just dockWorkerDialogueId
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , dimensions: [ WhatDimension, WhereDimension ]
  , supportsOrRefutes: Supports
  }

mayorInspectsGateFact :: Fact
mayorInspectsGateFact =
  { id: mayorInspectsGateFactId
  , description: "The mayor has been inspecting the marina gate more often than usual."
  , factType: InterviewFact
  , reliability: 0.7
  , falseLead: false
  , restricted: false
  , source: "Dock Worker"
  , sourceDialogueId: Just dockWorkerDialogueId
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , dimensions: [ WhoDimension, WhatDimension, WhereDimension ]
  , supportsOrRefutes: Supports
  }

mayorCarBeforeDawnFact :: Fact
mayorCarBeforeDawnFact =
  { id: mayorCarBeforeDawnFactId
  , description: "The dock worker saw the mayor's car outside the gate before dawn, near the unmarked crates."
  , factType: InterviewFact
  , reliability: 0.85
  , falseLead: false
  , restricted: false
  , source: "Dock Worker"
  , sourceDialogueId: Just dockWorkerDialogueId
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , dimensions: [ WhoDimension, WhenDimension, WhereDimension ]
  , supportsOrRefutes: Supports
  }

looseWinchFact :: Fact
looseWinchFact =
  { id: looseWinchFactId
  , description: "The mayor claims the marina noise complaint came from a loose winch."
  , factType: InterviewFact
  , reliability: 0.35
  , falseLead: true
  , restricted: false
  , source: "Mayor"
  , sourceDialogueId: Just mayorDialogueId
  , relatedTo: [ routineMaintenanceHypothesisId, marinaSmugglingHypothesisId ]
  , dimensions: [ WhatDimension, HowDimension ]
  , supportsOrRefutes: Refutes
  }

publicRecordsClaimFact :: Fact
publicRecordsClaimFact =
  { id: publicRecordsClaimFactId
  , description: "The mayor insists the office records are orderly and available through the proper channel."
  , factType: InterviewFact
  , reliability: 0.5
  , falseLead: false
  , restricted: false
  , source: "Mayor"
  , sourceDialogueId: Just mayorDialogueId
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , dimensions: [ WhoDimension, HowDimension ]
  , supportsOrRefutes: Neutral
  }

cratesThroughFencePhotoFact :: Fact
cratesThroughFencePhotoFact =
  { id: cratesThroughFencePhotoFactId
  , description: "A nighttime photo captures unmarked crates stacked behind the marina fence."
  , factType: PhotoFact
  , reliability: 0.9
  , falseLead: false
  , restricted: true
  , source: "Marina Fence"
  , sourceDialogueId: Nothing
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , dimensions: [ WhatDimension, WhenDimension, WhereDimension ]
  , supportsOrRefutes: Supports
  }

findFact :: FactId -> Maybe Fact
findFact factId
  | factId == lateNightCrateMovementFactId = Just lateNightCrateMovementFact
  | factId == unmarkedCratesFactId = Just unmarkedCratesFact
  | factId == mayorInspectsGateFactId = Just mayorInspectsGateFact
  | factId == mayorCarBeforeDawnFactId = Just mayorCarBeforeDawnFact
  | factId == looseWinchFactId = Just looseWinchFact
  | factId == publicRecordsClaimFactId = Just publicRecordsClaimFact
  | factId == cratesThroughFencePhotoFactId = Just cratesThroughFencePhotoFact
  | otherwise = Nothing