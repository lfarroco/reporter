module Game.Data.Facts where

import Prelude

import Data.Maybe (Maybe(..))
import Game.API (Fact, FactId(..), FactType(..), StoryDimension(..), Support(..))
import Game.Data.Hypotheses (marinaSmugglingHypothesisId, routineMaintenanceHypothesisId, mysterySmellDinerHypothesisId, mysterySmellSewerHypothesisId, gnomeTheftHypothesisId)
import Game.Data.Ids (dockWorkerDialogueId, mayorDialogueId, salDialogueId, mabelDialogueId, timmyDialogueId)

-- Marina smuggling facts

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

-- Mystery smell facts

smellComplaintsFactId :: FactId
smellComplaintsFactId = FactId "smell-complaints"

salGreaseTrapFactId :: FactId
salGreaseTrapFactId = FactId "sal-grease-trap"

healthInspectionPostponedFactId :: FactId
healthInspectionPostponedFactId = FactId "health-inspection-postponed"

sewerVentOpenFactId :: FactId
sewerVentOpenFactId = FactId "sewer-vent-open"

salBlamesSewerFactId :: FactId
salBlamesSewerFactId = FactId "sal-blames-sewer"

-- Gnome theft facts

missingGnomesFactId :: FactId
missingGnomesFactId = FactId "missing-gnomes"

wheelbarrowTracksFactId :: FactId
wheelbarrowTracksFactId = FactId "wheelbarrow-tracks"

timmySuspiciousFigureFactId :: FactId
timmySuspiciousFigureFactId = FactId "timmy-suspicious-figure"

gnomePhotoFactId :: FactId
gnomePhotoFactId = FactId "gnome-photo"

-- Marina smuggling fact records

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

-- Mystery smell fact records

smellComplaintsFact :: Fact
smellComplaintsFact =
  { id: smellComplaintsFactId
  , description: "Multiple residents have reported a persistent foul odor in the Town Square area. Mabel called it 'an assault on decency.'"
  , factType: InterviewFact
  , reliability: 0.7
  , falseLead: false
  , restricted: false
  , source: "Mabel"
  , sourceDialogueId: Just mabelDialogueId
  , relatedTo: [ mysterySmellDinerHypothesisId, mysterySmellSewerHypothesisId ]
  , dimensions: [ WhatDimension, WhereDimension ]
  , supportsOrRefutes: Supports
  }

salGreaseTrapFact :: Fact
salGreaseTrapFact =
  { id: salGreaseTrapFactId
  , description: "Sal accidentally admitted the diner's grease trap hasn't been serviced in six months. 'It's not broken, it's seasoned.'"
  , factType: InterviewFact
  , reliability: 0.85
  , falseLead: false
  , restricted: false
  , source: "Sal"
  , sourceDialogueId: Just salDialogueId
  , relatedTo: [ mysterySmellDinerHypothesisId ]
  , dimensions: [ WhatDimension, HowDimension, WhereDimension ]
  , supportsOrRefutes: Supports
  }

healthInspectionPostponedFact :: Fact
healthInspectionPostponedFact =
  { id: healthInspectionPostponedFactId
  , description: "Timmy's school newspaper source (his mom) says the diner health inspection was postponed twice."
  , factType: InterviewFact
  , reliability: 0.6
  , falseLead: false
  , restricted: false
  , source: "Timmy"
  , sourceDialogueId: Just timmyDialogueId
  , relatedTo: [ mysterySmellDinerHypothesisId ]
  , dimensions: [ WhatDimension, WhenDimension ]
  , supportsOrRefutes: Supports
  }

sewerVentOpenFact :: Fact
sewerVentOpenFact =
  { id: sewerVentOpenFactId
  , description: "An old sewer vent cover near the park was found propped open with a stick. The smell is stronger nearby."
  , factType: ObservationFact
  , reliability: 0.65
  , falseLead: false
  , restricted: false
  , source: "Memorial Park"
  , sourceDialogueId: Nothing
  , relatedTo: [ mysterySmellSewerHypothesisId ]
  , dimensions: [ WhatDimension, WhereDimension, HowDimension ]
  , supportsOrRefutes: Supports
  }

salBlamesSewerFact :: Fact
salBlamesSewerFact =
  { id: salBlamesSewerFactId
  , description: "Sal insists the smell is 'one hundred percent the old sewer system' and definitely not his kitchen."
  , factType: InterviewFact
  , reliability: 0.25
  , falseLead: true
  , restricted: false
  , source: "Sal"
  , sourceDialogueId: Just salDialogueId
  , relatedTo: [ mysterySmellSewerHypothesisId, mysterySmellDinerHypothesisId ]
  , dimensions: [ WhatDimension, HowDimension ]
  , supportsOrRefutes: Refutes
  }

-- Gnome theft fact records

missingGnomesFact :: Fact
missingGnomesFact =
  { id: missingGnomesFactId
  , description: "Three garden gnomes vanished from Memorial Park overnight. Mabel described the scene as 'a crime against whimsy.'"
  , factType: InterviewFact
  , reliability: 0.8
  , falseLead: false
  , restricted: false
  , source: "Mabel"
  , sourceDialogueId: Just mabelDialogueId
  , relatedTo: [ gnomeTheftHypothesisId ]
  , dimensions: [ WhatDimension, WhenDimension, WhereDimension ]
  , supportsOrRefutes: Supports
  }

wheelbarrowTracksFact :: Fact
wheelbarrowTracksFact =
  { id: wheelbarrowTracksFactId
  , description: "Fresh wheelbarrow tracks lead away from the empty gnome pedestals, heading toward the marina road."
  , factType: ObservationFact
  , reliability: 0.75
  , falseLead: false
  , restricted: false
  , source: "Memorial Park"
  , sourceDialogueId: Nothing
  , relatedTo: [ gnomeTheftHypothesisId ]
  , dimensions: [ HowDimension, WhereDimension ]
  , supportsOrRefutes: Supports
  }

timmySuspiciousFigureFact :: Fact
timmySuspiciousFigureFact =
  { id: timmySuspiciousFigureFactId
  , description: "Timmy claims he saw a figure in a trenchcoat wheeling 'something lumpy' past the park at night."
  , factType: InterviewFact
  , reliability: 0.4
  , falseLead: false
  , restricted: false
  , source: "Timmy"
  , sourceDialogueId: Just timmyDialogueId
  , relatedTo: [ gnomeTheftHypothesisId ]
  , dimensions: [ WhoDimension, WhenDimension ]
  , supportsOrRefutes: Supports
  }

gnomePhotoFact :: Fact
gnomePhotoFact =
  { id: gnomePhotoFactId
  , description: "A photo of the empty gnome pedestals shows fresh scrape marks and a single tiny hat left behind."
  , factType: PhotoFact
  , reliability: 0.85
  , falseLead: false
  , restricted: false
  , source: "Memorial Park"
  , sourceDialogueId: Nothing
  , relatedTo: [ gnomeTheftHypothesisId ]
  , dimensions: [ WhatDimension, WhereDimension ]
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
  | factId == smellComplaintsFactId = Just smellComplaintsFact
  | factId == salGreaseTrapFactId = Just salGreaseTrapFact
  | factId == healthInspectionPostponedFactId = Just healthInspectionPostponedFact
  | factId == sewerVentOpenFactId = Just sewerVentOpenFact
  | factId == salBlamesSewerFactId = Just salBlamesSewerFact
  | factId == missingGnomesFactId = Just missingGnomesFact
  | factId == wheelbarrowTracksFactId = Just wheelbarrowTracksFact
  | factId == timmySuspiciousFigureFactId = Just timmySuspiciousFigureFact
  | factId == gnomePhotoFactId = Just gnomePhotoFact
  | otherwise = Nothing