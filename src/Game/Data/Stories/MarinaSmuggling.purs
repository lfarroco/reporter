module Game.Data.Stories.MarinaSmuggling where

import Prelude

import Data.Foldable (elem)
import Data.Maybe (Maybe(..))
import Game.API (Lead, LeadId(..), LeadType(..), GameState, Hypothesis, HypothesisId(..), LocationId(..), OptionAction(..), PlayerOption, StoryDimension(..), Support(..), TimeOfDay(..), credibilityGate, trustGate)
import Game.Data.Ids (dockWorkerDialogueId, marinaId, marinaWarehouseId, mayorDialogueId, mayorOfficeId)
import Game.Data.Items (cameraItemId, rustyKeyItemId)
import Game.Data.Stories.Options (anyLeadKnown, backAndLeave, eitherOption, option, optionsWhen, optionsWhenAnyLead, repeatableIpQuestion)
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
  , reactions: []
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
  , reactions: []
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
  , reactions: []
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
  , reactions: []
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
  , reactions: []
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
  , reactions: []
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
  , reactions: []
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

marinaSmugglingResolved :: GameState -> Boolean
marinaSmugglingResolved state = "Marina Smuggling" `elem` state.resolvedStories

marinaInvestigationLeadIds :: Array LeadId
marinaInvestigationLeadIds =
  [ lateNightCrateMovementLeadId
  , unmarkedCratesLeadId
  , mayorInspectsGateLeadId
  , mayorCarBeforeDawnLeadId
  , looseWinchLeadId
  , publicRecordsClaimLeadId
  , cratesThroughFencePhotoLeadId
  ]

marinaInvestigationKnown :: GameState -> Boolean
marinaInvestigationKnown state = anyLeadKnown marinaInvestigationLeadIds state

mayorInvolvementKnown :: GameState -> Boolean
mayorInvolvementKnown state = anyLeadKnown [ mayorInspectsGateLeadId, mayorCarBeforeDawnLeadId ] state

dockWorkerMarinaOptions :: GameState -> Array PlayerOption
dockWorkerMarinaOptions state =
  if marinaSmugglingResolved state then
    [ option "ask how the marina changed" (SpeakAction "Way quieter now. Manifest checks are stricter, and nobody's moving anonymous crates in the dark anymore.")
    , option "ask if he feels safer talking" (SpeakAction "Yeah. People know the story now, so I don't feel like I'm one question away from losing my job.")
    ]
      <> backAndLeave "Marina's still busy, but at least it's honest work again."
  else
    [ option "ask about last night" (SpeakAndDiscoverLeadAction "After dark I heard chains drag and a truck leave with its lights off. That's not normal unloading." lateNightCrateMovementLeadId)
    , option "ask about the crates" (SpeakAndDiscoverLeadAction "The crates showed up with no shipping marks. Everyone was told not to ask who signed for them." unmarkedCratesLeadId)
    , repeatableIpQuestion "push for the truck route" 2 "Fine, fine. The truck took the coast road — not the highway. That's all I'll say."
    ]
      <> backAndLeave "All right. What angle are you chasing next?"

dockWorkerMayorOptions :: GameState -> Array PlayerOption
dockWorkerMayorOptions state =
  if marinaSmugglingResolved state then
    [ option "ask what happened at town hall" (SpeakAction "Auditors came through fast once your story landed. People are still pretending this was all routine, but nobody buys that now.")
    , option "ask if anyone retaliated" (SpeakAction "Not directly. Too many eyes on the docks now. That's probably the first good thing in months.")
    ]
      <> backAndLeave "You got what you needed out there."
  else
    [ option "ask about the mayor" (SpeakAndDiscoverLeadAction "The mayor started visiting the gate more often this week. He never used to care about dock work." mayorInspectsGateLeadId)
    ]
      <> optionsWhen
          (trustGate dockWorkerDialogueId 0.7 state)
          [ option "ask who signed for the crates" (SpeakAndDiscoverLeadAction "No manifest listed a sender, but I saw the mayor's car outside the gate before dawn." mayorCarBeforeDawnLeadId)
          , option "ask for warehouse access" (SpeakAndGainItemAction "Fine. Take this rusty key, but if anyone asks, you got it from the lock itself." rustyKeyItemId)
          ]
      <> backAndLeave "Fine. Ask something else."

mayorMarinaOptions :: GameState -> Array PlayerOption
mayorMarinaOptions state =
  if marinaSmugglingResolved state then
    [ option "ask about marina oversight now" (SpeakAction "Additional oversight measures are in place. The town will not revisit that period of administrative ambiguity.")
    , option "ask if he regrets dismissing the reports" (SpeakAction "Regret is not the operative term. Let's say I underestimated how quickly rumors become records.")
    ]
      <> backAndLeave "The town is moving forward."
  else
    [ option "ask about the marina" (SpeakAction "Routine inspections keep this town solvent. That is the only story there.")
    , option "ask about the noise complaint" (SpeakAndDiscoverLeadAction "A loose winch, nothing more. I would hate to see gossip dressed up as reporting." looseWinchLeadId)
    ]
      <> optionsWhen
          (credibilityGate 0.7 state)
          [ option "cite your published record" (SpeakAndAdjustTrustAction mayorDialogueId 0.15 "Impressive record. I'll admit the winch story may have been... an oversimplification.")
          ]
      <> backAndLeave "Then ask your next question."

mayorRecordsOptions :: GameState -> Array PlayerOption
mayorRecordsOptions state =
  if marinaSmugglingResolved state then
    [ option "ask whether records are now public" (SpeakAction "Summaries have been published, and archived requests are being processed. Slowly, but they are being processed.")
    , option "ask who handles requests now" (SpeakAction "A compliance clerk, not me directly. Which is exactly how it should have been from the start.")
    ]
      <> backAndLeave "I have already issued my statement."
  else
    [ option "ask about public records" (SpeakAndDiscoverLeadAction "My office keeps orderly books. If you need a statement, ask through the proper channel." publicRecordsClaimLeadId)
    , option "press for immediate access" (SpeakAction "You can file a formal request. My office does not run on rumors.")
    ]
      <> backAndLeave "Very well. Continue."

marinaLocationOptions :: GameState -> Array PlayerOption
marinaLocationOptions state =
  if marinaSmugglingResolved state then
    [ option "inspect the marina checkpoint logs" (SpeakAction "New check-in sheets are clipped to the gate post. Every late truck now carries a visible manifest number.")
    ]
  else if state.timeOfDay == Night && cameraItemId `elem` state.inventory then
    [ option "photograph the crates through the fence" (UseCameraAction "You line up a shot through the marina fence and catch the unmarked crates in the frame." cratesThroughFencePhotoLeadId)
    ]
  else
    []

mayorOfficeLocationOptions :: GameState -> Array PlayerOption
mayorOfficeLocationOptions state =
  if marinaSmugglingResolved state then
    [ option "read posted compliance memo" (SpeakAction "A new memo on the wall outlines after-hours shipping disclosures and mandatory third-party audits.")
    ]
  else
    optionsWhenAnyLead
      marinaInvestigationLeadIds
      state
      [ option "scan the mayor's visitor ledger" (SpeakAndDiscoverLeadAction "A half-covered visitor ledger shows repeated after-hours marina entries signed with the mayor's initials." mayorCarBeforeDawnLeadId)
      ]

marinaWarehouseLocationOptions :: GameState -> Array PlayerOption
marinaWarehouseLocationOptions state =
  if marinaSmugglingResolved state then
    [ option "check current crate markings" (SpeakAction "Crates now carry intact shipping codes and bright inspection tags. The old sanded-off marks are gone.")
    ]
  else
    [ option "check crate markings up close" (SpeakAndDiscoverLeadAction "Up close, several crate sides show sanded-off stencil marks where shipping identifiers should be." unmarkedCratesLeadId)
    ]

marinaSmugglingLocationDescription :: GameState -> Maybe String
marinaSmugglingLocationDescription state@{ location, timeOfDay }
  | not (marinaSmugglingResolved state) = Nothing
  | otherwise =
      case location.id, timeOfDay of
        LocationId "marina", Day -> Just "The marina smells like salt and diesel, but now every crate movement runs through visible checkpoint logs. Workers move with less tension, and no one pretends after-hours traffic is routine anymore."
        LocationId "marina", Night -> Just "The marina is quieter at night than it used to be. Floodlights cover the fence line, and tagged manifests hang from the gate office for every late shipment."
        LocationId "marina-warehouse", Day -> Just "Inside the warehouse, crates now carry clear identifiers and inspection tags. The hurried signs of concealment are gone."
        LocationId "marina-warehouse", Night -> Just "The warehouse is dim but orderly. Long shadows stretch under the security lights, broken by bright audit tags on stacked crates."
        LocationId "mayor-office", Day -> Just "Town Hall is still polished and formal, but new compliance memos and public disclosure notices are posted where everyone can see them."
        LocationId "mayor-office", Night -> Just "Town Hall is dark for the night. Through the window you can still make out the posted transparency notices on the lobby board."
        _, _ -> Nothing

dockWorkerRootOptions :: GameState -> Array PlayerOption
dockWorkerRootOptions state =
  [ eitherOption
      (marinaSmugglingResolved state)
      (option "ask about marina fallout" (SetDialogueNodeAction "dockworker-marina" "If you're doing a follow-up, ask what changed after your story."))
      (option "dig into marina operations" (SetDialogueNodeAction "dockworker-marina" "Keep it focused then. Ask me about the docks."))
  ]
  <> optionsWhen
    (marinaSmugglingResolved state || mayorInvolvementKnown state)
    [ eitherOption
      (marinaSmugglingResolved state)
      (option "ask about city response" (SetDialogueNodeAction "dockworker-mayor" "Town hall's been busy covering itself. Ask."))
      (option "dig into mayor involvement" (SetDialogueNodeAction "dockworker-mayor" "Careful with that line. I'll answer what I can."))
    ]

mayorRootOptions :: GameState -> Array PlayerOption
mayorRootOptions state =
  if marinaSmugglingResolved state then
    [ option "ask about post-investigation policy" (SetDialogueNodeAction "mayor-marina" "Policy updates are in place. Ask your follow-up questions.")
    , option "ask about records transparency" (SetDialogueNodeAction "mayor-records" "You want transparency details? Fine. Ask.")
    ]
  else
    optionsWhenAnyLead
      marinaInvestigationLeadIds
      state
      [ option "question marina operations" (SetDialogueNodeAction "mayor-marina" "If this is about the marina, keep your questions precise.")
      , option "question office records" (SetDialogueNodeAction "mayor-records" "Records are handled through proper channels. Ask directly if you must.")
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
    , starterRootDialogueContributions:
      [ { dialogueId: dockWorkerDialogueId, options: dockWorkerRootOptions }
      , { dialogueId: mayorDialogueId, options: mayorRootOptions }
      ]
  , rootDialogueContributions:
      []
    , alwaysVisibleLocationContributions: []
  , locationContributions:
      [ { locationId: marinaId, options: marinaLocationOptions }
      , { locationId: mayorOfficeId, options: mayorOfficeLocationOptions }
      , { locationId: marinaWarehouseId, options: marinaWarehouseLocationOptions }
      ]
    , locationDescriptionContributions:
      [ { describe: marinaSmugglingLocationDescription }
      ]
  , noticeboardLeads:
      [ "Lead: Noise complaint at the marina last night." ]
  }