module Game.Data.Facts where

import Prelude

import Data.Maybe (Maybe(..))
import Game.API (Fact, FactId(..), FactType(..), HypothesisId(..), Support(..))

marinaSmugglingHypothesisId :: HypothesisId
marinaSmugglingHypothesisId = HypothesisId "marina-smuggling"

routineMaintenanceHypothesisId :: HypothesisId
routineMaintenanceHypothesisId = HypothesisId "routine-maintenance"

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
  , restricted: false
  , source: "Dock Worker"
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , supportsOrRefutes: Supports
  }

unmarkedCratesFact :: Fact
unmarkedCratesFact =
  { id: unmarkedCratesFactId
  , description: "Unmarked crates arrived at the marina, and workers were told not to ask who signed for them."
  , factType: InterviewFact
  , reliability: 0.75
  , restricted: false
  , source: "Dock Worker"
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , supportsOrRefutes: Supports
  }

mayorInspectsGateFact :: Fact
mayorInspectsGateFact =
  { id: mayorInspectsGateFactId
  , description: "The mayor has been inspecting the marina gate more often than usual."
  , factType: InterviewFact
  , reliability: 0.7
  , restricted: false
  , source: "Dock Worker"
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , supportsOrRefutes: Supports
  }

mayorCarBeforeDawnFact :: Fact
mayorCarBeforeDawnFact =
  { id: mayorCarBeforeDawnFactId
  , description: "The dock worker saw the mayor's car outside the gate before dawn, near the unmarked crates."
  , factType: InterviewFact
  , reliability: 0.85
  , restricted: false
  , source: "Dock Worker"
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , supportsOrRefutes: Supports
  }

looseWinchFact :: Fact
looseWinchFact =
  { id: looseWinchFactId
  , description: "The mayor claims the marina noise complaint came from a loose winch."
  , factType: InterviewFact
  , reliability: 0.35
  , restricted: false
  , source: "Mayor"
  , relatedTo: [ routineMaintenanceHypothesisId, marinaSmugglingHypothesisId ]
  , supportsOrRefutes: Refutes
  }

publicRecordsClaimFact :: Fact
publicRecordsClaimFact =
  { id: publicRecordsClaimFactId
  , description: "The mayor insists the office records are orderly and available through the proper channel."
  , factType: InterviewFact
  , reliability: 0.5
  , restricted: false
  , source: "Mayor"
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , supportsOrRefutes: Neutral
  }

cratesThroughFencePhotoFact :: Fact
cratesThroughFencePhotoFact =
  { id: cratesThroughFencePhotoFactId
  , description: "A nighttime photo captures unmarked crates stacked behind the marina fence."
  , factType: PhotoFact
  , reliability: 0.9
  , restricted: true
  , source: "Marina Fence"
  , relatedTo: [ marinaSmugglingHypothesisId ]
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