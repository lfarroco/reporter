module Game.Data.Stories.MarinaSmuggling where

import Prelude

import Data.Foldable (elem)
import Data.Maybe (Maybe(..))
import Game.API (Fact, FactId(..), FactType(..), GameState, Hypothesis, HypothesisId(..), OptionAction(..), PlayerOption, StoryDimension(..), Support(..), TimeOfDay(..), credibilityGate, trustGate)
import Game.Data.Ids (dockWorkerDialogueId, marinaId, mayorDialogueId)
import Game.Data.Items (cameraItemId, rustyKeyItemId)
import Game.Data.Types (StoryContribution)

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

facts :: Array Fact
facts =
  [ lateNightCrateMovementFact
  , unmarkedCratesFact
  , mayorInspectsGateFact
  , mayorCarBeforeDawnFact
  , looseWinchFact
  , publicRecordsClaimFact
  , cratesThroughFencePhotoFact
  ]

dockWorkerMarinaOptions :: GameState -> Array PlayerOption
dockWorkerMarinaOptions state =
  [ { label: "ask about last night", action: SpeakAndDiscoverFactAction "After dark I heard chains drag and a truck leave with its lights off. That's not normal unloading." lateNightCrateMovementFactId }
  , { label: "ask about the crates", action: SpeakAndDiscoverFactAction "The crates showed up with no shipping marks. Everyone was told not to ask who signed for them." unmarkedCratesFactId }
  ]
    <> (if state.insight >= 2 then
        [ { label: "push for the truck route (2 IP)", action: SpendIPAndSpeakAction 2 "Fine, fine. The truck took the coast road — not the highway. That's all I'll say." } ]
      else
        [])
    <> [ { label: "back to broader questions", action: ClearDialogueNodeAction "All right. What angle are you chasing next?" }
       , { label: "leave conversation", action: EndDialogueAction }
       ]

dockWorkerMayorOptions :: GameState -> Array PlayerOption
dockWorkerMayorOptions state =
  [ { label: "ask about the mayor", action: SpeakAndDiscoverFactAction "The mayor started visiting the gate more often this week. He never used to care about dock work." mayorInspectsGateFactId }
  ]
    <> (if trustGate dockWorkerDialogueId 0.7 state then
        [ { label: "ask who signed for the crates", action: SpeakAndDiscoverFactAction "No manifest listed a sender, but I saw the mayor's car outside the gate before dawn." mayorCarBeforeDawnFactId }
        , { label: "ask for warehouse access", action: SpeakAndGainItemAction "Fine. Take this rusty key, but if anyone asks, you got it from the lock itself." rustyKeyItemId }
        ]
      else
        [])
    <> [ { label: "back to broader questions", action: ClearDialogueNodeAction "Fine. Ask something else." }
       , { label: "leave conversation", action: EndDialogueAction }
       ]

mayorMarinaOptions :: GameState -> Array PlayerOption
mayorMarinaOptions state =
  [ { label: "ask about the marina", action: SpeakAction "Routine inspections keep this town solvent. That is the only story there." }
  , { label: "ask about the noise complaint", action: SpeakAndDiscoverFactAction "A loose winch, nothing more. I would hate to see gossip dressed up as reporting." looseWinchFactId }
  ]
    <> (if credibilityGate 0.7 state then
        [ { label: "cite your published record", action: SpeakAndAdjustTrustAction mayorDialogueId 0.15 "Impressive record. I'll admit the winch story may have been... an oversimplification." } ]
      else
        [])
    <> [ { label: "back to broader questions", action: ClearDialogueNodeAction "Then ask your next question." }
       , { label: "leave conversation", action: EndDialogueAction }
       ]

mayorRecordsOptions :: GameState -> Array PlayerOption
mayorRecordsOptions _ =
  [ { label: "ask about public records", action: SpeakAndDiscoverFactAction "My office keeps orderly books. If you need a statement, ask through the proper channel." publicRecordsClaimFactId }
  , { label: "press for immediate access", action: SpeakAction "You can file a formal request. My office does not run on rumors." }
  , { label: "back to broader questions", action: ClearDialogueNodeAction "Very well. Continue." }
  , { label: "leave conversation", action: EndDialogueAction }
  ]

marinaLocationOptions :: GameState -> Array PlayerOption
marinaLocationOptions state =
  if state.timeOfDay == Night && cameraItemId `elem` state.inventory then
    [ { label: "photograph the crates through the fence", action: UseCameraAction "You line up a shot through the marina fence and catch the unmarked crates in the frame." cratesThroughFencePhotoFactId } ]
  else
    []

dockWorkerRootOptions :: GameState -> Array PlayerOption
dockWorkerRootOptions _ =
  [ { label: "dig into marina operations", action: SetDialogueNodeAction "dockworker-marina" "Keep it focused then. Ask me about the docks." }
  , { label: "dig into mayor involvement", action: SetDialogueNodeAction "dockworker-mayor" "Careful with that line. I'll answer what I can." }
  ]

mayorRootOptions :: GameState -> Array PlayerOption
mayorRootOptions _ =
  [ { label: "question marina operations", action: SetDialogueNodeAction "mayor-marina" "If this is about the marina, keep your questions precise." }
  , { label: "question office records", action: SetDialogueNodeAction "mayor-records" "Records are handled through proper channels. Ask directly if you must." }
  ]

storyContribution :: StoryContribution
storyContribution =
  { hypotheses
  , facts
  , dialogueContributions:
      [ { dialogueId: dockWorkerDialogueId, node: Just "dockworker-marina", options: dockWorkerMarinaOptions }
      , { dialogueId: dockWorkerDialogueId, node: Just "dockworker-mayor", options: dockWorkerMayorOptions }
      , { dialogueId: mayorDialogueId, node: Just "mayor-marina", options: mayorMarinaOptions }
      , { dialogueId: mayorDialogueId, node: Just "mayor-records", options: mayorRecordsOptions }
      ]
  , rootDialogueContributions:
      [ { dialogueId: dockWorkerDialogueId, options: dockWorkerRootOptions }
      , { dialogueId: mayorDialogueId, options: mayorRootOptions }
      ]
  , locationContributions:
      [ { locationId: marinaId, options: marinaLocationOptions }
      ]
  , noticeboardLeads:
      [ "Lead: Noise complaint at the marina last night." ]
  }