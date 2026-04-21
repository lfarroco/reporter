module Game.Data.Stories.MysterySmell where

import Prelude

import Data.Foldable (elem)
import Data.Maybe (Maybe(..))
import Game.API (Lead, LeadId(..), LeadType(..), GameState, Hypothesis, HypothesisId(..), LocationId(..), OptionAction(..), PlayerOption, StoryDimension(..), Support(..), TimeOfDay(..), leadGate, trustGate)
import Game.Data.Ids (dinerId, dockWorkerDialogueId, mabelDialogueId, parkId, salDialogueId, timmyDialogueId, townSquareId)
import Game.Data.Stories.Options (backAndLeave, eitherOption, option, optionsWhen, repeatableIpQuestion)
import Game.Data.Types (StoryContribution)

mysterySmellDinerHypothesisId :: HypothesisId
mysterySmellDinerHypothesisId = HypothesisId "mystery-smell-diner"

mysterySmellSewerHypothesisId :: HypothesisId
mysterySmellSewerHypothesisId = HypothesisId "mystery-smell-sewer"

hypotheses :: Array Hypothesis
hypotheses =
  [ { id: mysterySmellDinerHypothesisId
    , description: "Sal's Diner is the source of the mysterious smell"
    }
  , { id: mysterySmellSewerHypothesisId
    , description: "The old sewer system is causing the mysterious odor"
    }
  ]

smellComplaintsLeadId :: LeadId
smellComplaintsLeadId = LeadId "smell-complaints"

salGreaseTrapLeadId :: LeadId
salGreaseTrapLeadId = LeadId "sal-grease-trap"

healthInspectionPostponedLeadId :: LeadId
healthInspectionPostponedLeadId = LeadId "health-inspection-postponed"

sewerVentOpenLeadId :: LeadId
sewerVentOpenLeadId = LeadId "sewer-vent-open"

salBlamesSewerLeadId :: LeadId
salBlamesSewerLeadId = LeadId "sal-blames-sewer"

smellComplaintsLead :: Lead
smellComplaintsLead =
  { id: smellComplaintsLeadId
  , description: "Multiple residents have reported a persistent foul odor in the Town Square area."
  , leadType: InterviewLead
  , reliability: 0.7
  , falseLead: false
  , restricted: false
  , source: "Mabel"
  , sourceDialogueId: Just mabelDialogueId
  , relatedTo: [ mysterySmellDinerHypothesisId, mysterySmellSewerHypothesisId ]
  , dimensions: [ WhatDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  }

salGreaseTrapLead :: Lead
salGreaseTrapLead =
  { id: salGreaseTrapLeadId
  , description: "Sal accidentally admitted the diner's grease trap hasn't been serviced in six months. 'It's not broken, it's seasoned.'"
  , leadType: InterviewLead
  , reliability: 0.85
  , falseLead: false
  , restricted: false
  , source: "Sal"
  , sourceDialogueId: Just salDialogueId
  , relatedTo: [ mysterySmellDinerHypothesisId ]
  , dimensions: [ WhatDimension, HowDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  }

healthInspectionPostponedLead :: Lead
healthInspectionPostponedLead =
  { id: healthInspectionPostponedLeadId
  , description: "Timmy's school newspaper source (his mom) says the diner health inspection was postponed twice."
  , leadType: InterviewLead
  , reliability: 0.6
  , falseLead: false
  , restricted: false
  , source: "Timmy"
  , sourceDialogueId: Just timmyDialogueId
  , relatedTo: [ mysterySmellDinerHypothesisId ]
  , dimensions: [ WhatDimension, WhenDimension ]
  , supportsOrContradicts: Supports
  }

sewerVentOpenLead :: Lead
sewerVentOpenLead =
  { id: sewerVentOpenLeadId
  , description: "An old sewer vent cover near the park was found propped open with a stick. The smell is stronger nearby."
  , leadType: ObservationLead
  , reliability: 0.65
  , falseLead: false
  , restricted: false
  , source: "Memorial Park"
  , sourceDialogueId: Nothing
  , relatedTo: [ mysterySmellSewerHypothesisId ]
  , dimensions: [ WhatDimension, WhereDimension, HowDimension ]
  , supportsOrContradicts: Supports
  }

salBlamesSewerLead :: Lead
salBlamesSewerLead =
  { id: salBlamesSewerLeadId
  , description: "Sal insists the smell is 'one hundred percent the old sewer system' and definitely not his kitchen."
  , leadType: InterviewLead
  , reliability: 0.25
  , falseLead: true
  , restricted: false
  , source: "Sal"
  , sourceDialogueId: Just salDialogueId
  , relatedTo: [ mysterySmellSewerHypothesisId, mysterySmellDinerHypothesisId ]
  , dimensions: [ WhatDimension, HowDimension ]
  , supportsOrContradicts: Refutes
  }

leads :: Array Lead
leads =
  [ smellComplaintsLead
  , salGreaseTrapLead
  , healthInspectionPostponedLead
  , sewerVentOpenLead
  , salBlamesSewerLead
  ]

mysterySmellResolved :: GameState -> Boolean
mysterySmellResolved state = "Mystery Smell" `elem` state.resolvedStories

mabelSmellOptions :: GameState -> Array PlayerOption
mabelSmellOptions state =
  if mysterySmellResolved state then
    [ option "ask about the smell" (SpeakAction "I can finally stand in the square without clutching a handkerchief. I never thought I'd miss plain old town air this much.")
    , option "ask who she credits" (SpeakAction "You did the legwork, and the town had to act. Miracles DO happen. I already wrote the mayor a thank-you note and a complaint about response time.")
    ]
      <> backAndLeave "Hmph. What else do you want to know? I know EVERYTHING that happens in this town."
  else
    [ option "ask about the smell" (SpeakAndDiscoverLeadAction "The SMELL. Don't get me started. Actually, do get me started. It's been three weeks. Three weeks of breathing through my mouth. I've written fourteen letters to the council. Fourteen! It's an assault on decency is what it is." smellComplaintsLeadId)
    , option "ask who she thinks is responsible" (SpeakAction "Well, I'm not one to point fingers, but have you BEEN to Sal's kitchen? I ordered the meatloaf once in 2019 and I'm still recovering. Emotionally and digestively.")
    ]
      <> backAndLeave "Hmph. What else do you want to know? I know EVERYTHING that happens in this town."

salKitchenOptions :: GameState -> Array PlayerOption
salKitchenOptions state =
  [ if mysterySmellResolved state then
      option "ask about the smell" (SpeakAction "Yeah, okay, the kitchen needed work. The grease trap is getting serviced on schedule now. You can quote me as saying I run a cleaner ship.")
    else
      option "ask about the smell" (SpeakAndDiscoverLeadAction "That smell? That is ONE HUNDRED PERCENT the old sewer system. My kitchen is spotless. Well, mostly spotless. The point is, it's the sewer." salBlamesSewerLeadId)
  ]
    <> optionsWhen
        (trustGate salDialogueId 0.6 state)
        [ option "ask about the grease trap" (SpeakAndDiscoverLeadAction "Look, the grease trap is FINE. It's not 'broken,' it's... seasoned. Six months without service just means it's at peak flavor absorption. That's science." salGreaseTrapLeadId)
        ]
    <> [ repeatableIpQuestion "press Sal on the health inspection" 2 "The inspector came TWICE and both times I was... reorganizing the kitchen. Coincidence! These things happen when you run a tight ship. Which I do. Tightly."
       ]
    <> backAndLeave "Anyway! What else can I get you? Besides health code accusations?"

salGossipOptions :: GameState -> Array PlayerOption
salGossipOptions _ =
  [ option "ask what people are saying" (SpeakAction "Oh, everyone's got theories. Mabel thinks it's the end of civilization. Timmy keeps trying to interview my dishwasher. The mayor hasn't eaten here in weeks, which honestly is suspicious on its own.")
  , option "ask about the mayor" (SpeakAction "The mayor? He used to come in every Tuesday for the meatloaf special. Stopped about a month ago. Said he was 'too busy.' With what, I ask you? Being mayor isn't THAT hard.")
  ]
    <> backAndLeave "But what do I know? I just cook eggs."

timmyTipsOptions :: GameState -> Array PlayerOption
timmyTipsOptions state =
  optionsWhen
    (mysterySmellResolved state)
    [ option "ask for a follow-up column" (SpeakAction "New headline: 'Town Finally Smells Normal, Thanks To Journalism.' Subheadline: 'Reporter refuses to comment on whether this counts as investigative fragrance work.'")
    ]
    <> optionsWhen
        (trustGate timmyDialogueId 0.5 state && leadGate smellComplaintsLeadId state)
        [ option "ask about the diner health inspection" (SpeakAndDiscoverLeadAction "Okay so my source — and I can't reveal who it is but it's my mom — says the health inspector tried to visit Sal's TWICE and both times Sal said he was 'closed for renovations.' There were customers inside both times." healthInspectionPostponedLeadId)
        ]
    <> [ option "ask about the smell" (SpeakAndDiscoverLeadAction "I've been investigating the smell for my column 'Timmy's Hot Takes.' Current theory: it's either Sal's kitchen or an ancient evil awakening beneath the town. I'm leaning toward the ancient evil but my editor — that's also me — thinks it's less likely." smellComplaintsLeadId)
       ]
    <> optionsWhen
        (dockWorkerDialogueId `elem` state.metDialogues)
        [ option "ask about the marina" (SpeakAction "The marina? Oh yeah, something weird is going on there. I tried to investigate but the dock worker told me to 'go do my homework.' Which, fair, I was behind on fractions.")
        ]
    <> backAndLeave "I've got more scoops if you need them. Metaphorical scoops. And also literal scoops, I have ice cream."

parkLocationOptions :: GameState -> Array PlayerOption
parkLocationOptions _ =
  [ option "inspect the old sewer vent" (SpeakAndDiscoverLeadAction "An old iron sewer vent near the gazebo has its cover propped open with a stick. The smell is noticeably worse here. Someone — or something — opened this recently." sewerVentOpenLeadId)
  ]

townSquareLocationOptions :: GameState -> Array PlayerOption
townSquareLocationOptions state =
  if leadGate smellComplaintsLeadId state then
    []
  else
    [ option "track odor reports around the square" (SpeakAndDiscoverLeadAction "You compare handwritten complaints pinned near the notice board. Most reports cluster around the diner corner and spread outward with the wind." smellComplaintsLeadId)
    ]

dinerLocationOptions :: GameState -> Array PlayerOption
dinerLocationOptions _ =
  [ option "inspect the diner back drain" (SpeakAndDiscoverLeadAction "Behind the diner, a clogged drain and a neglected grease trap vent are doing no favors for the neighborhood air." salGreaseTrapLeadId)
  ]

salRootOptions :: GameState -> Array PlayerOption
salRootOptions state =
  [ eitherOption
      (mysterySmellResolved state)
      (option "ask about kitchen cleanup" (SetDialogueNodeAction "sal-kitchen" "Yeah, yeah, cleanup. Ask."))
      (option "ask about the kitchen" (SetDialogueNodeAction "sal-kitchen" "The kitchen? My kitchen is a TEMPLE. But fine, ask your questions."))
  ]

mabelRootOptions :: GameState -> Array PlayerOption
mabelRootOptions state =
  [ eitherOption
      (mysterySmellResolved state)
      (option "ask if the square smells better" (SetDialogueNodeAction "mabel-smell" "Finally, a sensible question."))
      (option "ask about the mysterious smell" (SetDialogueNodeAction "mabel-smell" "THE SMELL. Yes. Let me tell you about THE SMELL."))
  ]

mysterySmellLocationDescription :: GameState -> Maybe String
mysterySmellLocationDescription state@{ location, timeOfDay }
  | not (mysterySmellResolved state) = Nothing
  | otherwise =
      case location.id, timeOfDay of
        LocationId "town-square", Day -> Just "The square is busy enough to hide a rumor in plain sight. The public notice board faces the crossroads between the marina, town hall, and your office. The air smells cleaner now that the source has been dealt with. Sal's Diner sits on the corner, and the path to Memorial Park winds off to the right."
        LocationId "town-square", Night -> Just "The square empties out after dark. The notice board creaks in the wind, and the streetlamp throws long shadows across the bench. For once, the night air is clear."
        LocationId "diner", Day -> Just "The diner still smells like burnt coffee, but the greasy stench that used to leak into the square has eased. A handwritten sign reads 'VOTED BEST EGGS 1987.' The once-hidden health inspection certificate now hangs in plain sight."
        LocationId "diner", Night -> Just "The diner is closed, but the neon 'OPEN' sign still flickers uncertainly. The heavy odor that used to cling to the doorway is mostly gone."
        LocationId "park", Day -> Just "A modest park with a gazebo, two benches, and a row of pedestals where garden gnomes once stood in cheerful formation. Three pedestals are conspicuously empty. The air is finally fresh instead of sour."
        LocationId "park", Night -> Just "The park is still and dark. The empty gnome pedestals cast eerie little shadows under the streetlight. The sewer vent is quiet now, and the worst of the odor is gone."
        _, _ -> Nothing

storyContribution :: StoryContribution
storyContribution =
  { name: "Mystery Smell"
  , hypotheses
  , leads
  , dialogueContributions:
      [ { dialogueId: mabelDialogueId, node: Just "mabel-smell", options: mabelSmellOptions }
      , { dialogueId: salDialogueId, node: Just "sal-kitchen", options: salKitchenOptions }
      , { dialogueId: salDialogueId, node: Just "sal-gossip", options: salGossipOptions }
      , { dialogueId: timmyDialogueId, node: Just "timmy-tips", options: timmyTipsOptions }
      ]
  , rootDialogueContributions:
      [ { dialogueId: salDialogueId, options: salRootOptions }
      , { dialogueId: mabelDialogueId, options: mabelRootOptions }
      ]
  , locationContributions:
      [ { locationId: parkId, options: parkLocationOptions }
      , { locationId: townSquareId, options: townSquareLocationOptions }
      , { locationId: dinerId, options: dinerLocationOptions }
      ]
    , locationDescriptionContributions:
      [ { describe: mysterySmellLocationDescription }
      ]
  , noticeboardLeads:
      [ "Lead: Residents report mysterious smell near Town Square." ]
  }