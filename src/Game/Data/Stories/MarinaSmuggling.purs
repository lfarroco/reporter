module Game.Data.Stories.MarinaSmuggling where

import Prelude

import Data.Foldable (elem)
import Data.Maybe (Maybe(..))
import Game.API (Lead, LeadId(..), LeadType(..), GameState, Hypothesis, HypothesisId(..), OptionAction(..), PlayerOption, StoryDimension(..), Support(..), TimeOfDay(..), credibilityGate, trustGate)
import Game.Data.Ids (dockWorkerDialogueId, marinaId, marinaWarehouseId, mayorDialogueId, mayorOfficeId)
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

lateNightCrateMovementLeadId :: LeadId
lateNightCrateMovementLeadId = LeadId "late-night-crate-movement"

unmarkedCratesLeadId :: LeadId
unmarkedCratesLeadId = LeadId "unmarked-crates"

mayorInspectsGateLeadId :: LeadId
mayorInspectsGateLeadId = LeadId "mayor-inspects-gate"

mayorCarBeforeDawnLeadId :: LeadId
mayorCarBeforeDawnLeadId = LeadId "mayor-car-before-dawn"

looseWinchLeadId :: LeadId
looseWinchLeadId = LeadId "loose-winch"

publicRecordsClaimLeadId :: LeadId
publicRecordsClaimLeadId = LeadId "public-records-claim"

cratesThroughFencePhotoLeadId :: LeadId
cratesThroughFencePhotoLeadId = LeadId "crates-through-fence-photo"

lateNightCrateMovementLead :: Lead
lateNightCrateMovementLead =
  { id: lateNightCrateMovementLeadId
  , description: "The dock worker heard chains drag and a truck leave the marina after dark with its lights off."
  , leadType: InterviewLead
  , reliability: 0.8
  , falseLead: false
  , restricted: false
  , source: "Dock Worker"
  , sourceDialogueId: Just dockWorkerDialogueId
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , dimensions: [ WhoDimension, WhatDimension, WhenDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  }

unmarkedCratesLead :: Lead
unmarkedCratesLead =
  { id: unmarkedCratesLeadId
  , description: "Unmarked crates arrived at the marina, and workers were told not to ask who signed for them."
  , leadType: InterviewLead
  , reliability: 0.75
  , falseLead: false
  , restricted: false
  , source: "Dock Worker"
  , sourceDialogueId: Just dockWorkerDialogueId
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , dimensions: [ WhatDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  }

mayorInspectsGateLead :: Lead
mayorInspectsGateLead =
  { id: mayorInspectsGateLeadId
  , description: "The mayor has been inspecting the marina gate more often than usual."
  , leadType: InterviewLead
  , reliability: 0.7
  , falseLead: false
  , restricted: false
  , source: "Dock Worker"
  , sourceDialogueId: Just dockWorkerDialogueId
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , dimensions: [ WhoDimension, WhatDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  }

mayorCarBeforeDawnLead :: Lead
mayorCarBeforeDawnLead =
  { id: mayorCarBeforeDawnLeadId
  , description: "The dock worker saw the mayor's car outside the gate before dawn, near the unmarked crates."
  , leadType: InterviewLead
  , reliability: 0.85
  , falseLead: false
  , restricted: false
  , source: "Dock Worker"
  , sourceDialogueId: Just dockWorkerDialogueId
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , dimensions: [ WhoDimension, WhenDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  }

looseWinchLead :: Lead
looseWinchLead =
  { id: looseWinchLeadId
  , description: "The mayor claims the marina noise complaint came from a loose winch."
  , leadType: InterviewLead
  , reliability: 0.35
  , falseLead: true
  , restricted: false
  , source: "Mayor"
  , sourceDialogueId: Just mayorDialogueId
  , relatedTo: [ routineMaintenanceHypothesisId, marinaSmugglingHypothesisId ]
  , dimensions: [ WhatDimension, HowDimension ]
  , supportsOrContradicts: Refutes
  }

publicRecordsClaimLead :: Lead
publicRecordsClaimLead =
  { id: publicRecordsClaimLeadId
  , description: "The mayor insists the office records are orderly and available through the proper channel."
  , leadType: InterviewLead
  , reliability: 0.5
  , falseLead: false
  , restricted: false
  , source: "Mayor"
  , sourceDialogueId: Just mayorDialogueId
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , dimensions: [ WhoDimension, HowDimension ]
  , supportsOrContradicts: Neutral
  }

cratesThroughFencePhotoLead :: Lead
cratesThroughFencePhotoLead =
  { id: cratesThroughFencePhotoLeadId
  , description: "A nighttime photo captures unmarked crates stacked behind the marina fence."
  , leadType: PhotoLead
  , reliability: 0.9
  , falseLead: false
  , restricted: true
  , source: "Marina Fence"
  , sourceDialogueId: Nothing
  , relatedTo: [ marinaSmugglingHypothesisId ]
  , dimensions: [ WhatDimension, WhenDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  }

leads :: Array Lead
leads =
  [ lateNightCrateMovementLead
  , unmarkedCratesLead
  , mayorInspectsGateLead
  , mayorCarBeforeDawnLead
  , looseWinchLead
  , publicRecordsClaimLead
  , cratesThroughFencePhotoLead
  ]

dockWorkerMarinaOptions :: GameState -> Array PlayerOption
dockWorkerMarinaOptions state =
  [ { label: "ask about last night", action: SpeakAndDiscoverLeadAction "After dark I heard chains drag and a truck leave with its lights off. That's not normal unloading." lateNightCrateMovementLeadId }
  , { label: "ask about the crates", action: SpeakAndDiscoverLeadAction "The crates showed up with no shipping marks. Everyone was told not to ask who signed for them." unmarkedCratesLeadId }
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
  [ { label: "ask about the mayor", action: SpeakAndDiscoverLeadAction "The mayor started visiting the gate more often this week. He never used to care about dock work." mayorInspectsGateLeadId }
  ]
    <> (if trustGate dockWorkerDialogueId 0.7 state then
        [ { label: "ask who signed for the crates", action: SpeakAndDiscoverLeadAction "No manifest listed a sender, but I saw the mayor's car outside the gate before dawn." mayorCarBeforeDawnLeadId }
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
  , { label: "ask about the noise complaint", action: SpeakAndDiscoverLeadAction "A loose winch, nothing more. I would hate to see gossip dressed up as reporting." looseWinchLeadId }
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
  [ { label: "ask about public records", action: SpeakAndDiscoverLeadAction "My office keeps orderly books. If you need a statement, ask through the proper channel." publicRecordsClaimLeadId }
  , { label: "press for immediate access", action: SpeakAction "You can file a formal request. My office does not run on rumors." }
  , { label: "back to broader questions", action: ClearDialogueNodeAction "Very well. Continue." }
  , { label: "leave conversation", action: EndDialogueAction }
  ]

marinaLocationOptions :: GameState -> Array PlayerOption
marinaLocationOptions state =
  if state.timeOfDay == Night && cameraItemId `elem` state.inventory then
    [ { label: "photograph the crates through the fence", action: UseCameraAction "You line up a shot through the marina fence and catch the unmarked crates in the frame." cratesThroughFencePhotoLeadId } ]
  else
    []

mayorOfficeLocationOptions :: GameState -> Array PlayerOption
mayorOfficeLocationOptions _ =
  [ { label: "scan the mayor's visitor ledger", action: SpeakAndDiscoverLeadAction "A half-covered visitor ledger shows repeated after-hours marina entries signed with the mayor's initials." mayorCarBeforeDawnLeadId }
  ]

marinaWarehouseLocationOptions :: GameState -> Array PlayerOption
marinaWarehouseLocationOptions _ =
  [ { label: "check crate markings up close", action: SpeakAndDiscoverLeadAction "Up close, several crate sides show sanded-off stencil marks where shipping identifiers should be." unmarkedCratesLeadId }
  ]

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
  { name: "Marina Smuggling"
  , hypotheses
  , leads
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
      , { locationId: mayorOfficeId, options: mayorOfficeLocationOptions }
      , { locationId: marinaWarehouseId, options: marinaWarehouseLocationOptions }
      ]
  , noticeboardLeads:
      [ "Lead: Noise complaint at the marina last night." ]
  }