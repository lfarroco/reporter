module Game.Data.Stories.MysterySmell where

import Prelude

import Data.Maybe (Maybe(..))
import Game.API (Lead, LeadId(..), LeadType(..), GameState, LocationId(..), OptionAction(..), PlayerOption, StoryDimension(..), Support(..), TimeOfDay(..), leadGate, storyResolved, trustGate)
import Game.Data.Ids (dinerId, mabelDialogueId, parkId, salDialogueId, timmyDialogueId, townSquareId)
import Game.Data.Stories.Options (backAndLeave, baseLead, eitherOption, option, optionsWhen, repeatableIpLeadQuestion)
import Game.Data.Types (StoryContribution)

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
smellComplaintsLead = baseLead
  { id = smellComplaintsLeadId
  , description = "Multiple residents have reported a persistent foul odor hanging over Town Square for three weeks."
  , source = "Town Square residents"
  , sourceDialogueId = Just mabelDialogueId
  , dimensions = [ WhatDimension, WhereDimension ]
  }

salGreaseTrapLead :: Lead
salGreaseTrapLead = baseLead
  { id = salGreaseTrapLeadId
  , description = "Sal admitted the diner's grease trap hasn't been serviced in six months: 'It's not broken, it's seasoned.'"
  , source = "Sal"
  , sourceDialogueId = Just salDialogueId
  , dimensions = [ WhoDimension, WhatDimension, HowDimension, WhereDimension ]
  }

healthInspectionPostponedLead :: Lead
healthInspectionPostponedLead = baseLead
  { id = healthInspectionPostponedLeadId
  , description = "The health inspector tried to visit Sal's Diner twice, and both times Sal stalled the inspection."
  , source = "Timmy"
  , sourceDialogueId = Just timmyDialogueId
  , dimensions = [ WhoDimension, WhatDimension, WhenDimension ]
  }

sewerVentOpenLead :: Lead
sewerVentOpenLead = baseLead
  { id = sewerVentOpenLeadId
  , description = "An old sewer vent cover near Memorial Park was propped open with a stick, letting fumes pour out."
  , leadType = ObservationLead
  , source = "Memorial Park"
  , dimensions = [ WhatDimension, WhereDimension, HowDimension ]
  }

salBlamesSewerLead :: Lead
salBlamesSewerLead = baseLead
  { id = salBlamesSewerLeadId
  , description = "Sal insists the smell is 'one hundred percent the old sewer system' and definitely not his kitchen."
  , source = "Sal"
  , sourceDialogueId = Just salDialogueId
  , dimensions = [ WhatDimension, HowDimension ]
  , supportsOrContradicts = Refutes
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
mysterySmellResolved = storyResolved "Mystery Smell"

mabelSmellOptions :: GameState -> Array PlayerOption
mabelSmellOptions state =
  if mysterySmellResolved state then
    [ option "ask about the smell" (SpeakAction "I can finally stand in the square without clutching a handkerchief. I never thought I'd miss plain old town air this much.")
    , option "ask who she credits" (SpeakAction "You did the legwork, and the town had to act. Miracles DO happen. I already sent town hall a thank-you note and a complaint about response time.")
    ]
      <> backAndLeave "Hmph. What else do you want to know? I know EVERYTHING that happens in this town."
  else
    [ option "ask about the smell" (SpeakAndDiscoverLeadAction "The SMELL. Don't get me started. Actually, do get me started. It's been three weeks. Three weeks of breathing through my mouth. I've written fourteen letters to the council. Fourteen! It's an assault on decency is what it is." smellComplaintsLeadId)
    , option "ask who she thinks is responsible" (SpeakAction "Well, I'm not one to point fingers, but have you BEEN to Sal's kitchen? I ordered the meatloaf once in 2019 and I'm still recovering. Emotionally and digestively.")
    ]
      <> backAndLeave "Hmph. What else do you want to know? I know EVERYTHING that happens in this town."

salKitchenOptions :: GameState -> Array PlayerOption
salKitchenOptions state =
  if mysterySmellResolved state then
    [ option "ask how the cleanup went" (SpeakAction "Yeah, okay, the kitchen needed work. The grease trap is getting serviced on schedule now. You can quote me as saying I run a cleaner ship.")
    , option "ask how business is doing" (SpeakAction "Half the Tuesday meatloaf crowd came back already. Turns out people like breathing while they eat. Who knew?")
    ]
      <> backAndLeave "Anyway, pull up a stool anytime."
  else
    [ option "ask about the smell" (SpeakAndDiscoverLeadAction "That smell? That is ONE HUNDRED PERCENT the old sewer system. My kitchen is spotless. Well, mostly spotless. The point is, it's the sewer." salBlamesSewerLeadId)
    ]
      <> optionsWhen
          (trustGate salDialogueId 0.6 state)
          [ option "ask about the grease trap" (SpeakAndDiscoverLeadAction "Look, the grease trap is FINE. It's not 'broken,' it's... seasoned. Six months without service just means it's at peak flavor absorption. That's science." salGreaseTrapLeadId)
          ]
      <> [ repeatableIpLeadQuestion
            "press Sal on the health inspection"
            2
            "The inspector came TWICE and both times I was... reorganizing the kitchen. Coincidence! These things happen when you run a tight ship. Which I do. Tightly."
            healthInspectionPostponedLeadId
         ]
      <> backAndLeave "Anyway! What else can I get you? Besides health code accusations?"

salGossipOptions :: GameState -> Array PlayerOption
salGossipOptions _ =
  [ option "ask what people are saying" (SpeakAction "Oh, everyone's got theories. Mabel thinks it's the end of civilization. Timmy keeps trying to interview my dishwasher. Even the town council stopped ordering the Tuesday meatloaf.")
  , option "ask about the Tuesday regulars" (SpeakAction "Used to pack the counter every Tuesday for the meatloaf special. Half of them vanished about a month ago—right when the smell rolled into the square. Coincidence, obviously.")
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
    <> [ option "ask about the smell" (SpeakAndDiscoverLeadAction "I've been investigating the smell for my column 'Timmy's Hot Takes.' Current theory: it's either Sal's kitchen or an ancient evil awakening beneath the town. I'm leaning toward the ancient evil, but my editor — that's also me — thinks it's less likely." smellComplaintsLeadId)
       ]
    <> backAndLeave "I've got more scoops if you need them. Metaphorical scoops. And also literal scoops, I have ice cream."

parkLocationOptions :: GameState -> Array PlayerOption
parkLocationOptions state =
  optionsWhen
    (not (leadGate sewerVentOpenLeadId state))
    [ option "inspect the old sewer vent" (SpeakAndDiscoverLeadAction "An old iron sewer vent near the gazebo has its cover propped open with a stick. The smell is noticeably worse here. Someone — or something — opened this recently." sewerVentOpenLeadId)
    ]

townSquareLocationOptions :: GameState -> Array PlayerOption
townSquareLocationOptions state =
  optionsWhen
    (not (leadGate smellComplaintsLeadId state))
    [ option "track odor reports around the square" (SpeakAndDiscoverLeadAction "You compare handwritten complaints pinned near the notice board. Most reports cluster around the diner corner and spread outward with the wind." smellComplaintsLeadId)
    ]

dinerLocationOptions :: GameState -> Array PlayerOption
dinerLocationOptions state =
  optionsWhen
    (not (leadGate salGreaseTrapLeadId state))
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
  | mysterySmellResolved state = Nothing
  | otherwise =
      case location.id, timeOfDay of
        LocationId "town-square", Day -> Just "A faint but unpleasant odor hangs in the air."
        LocationId "town-square", Night -> Just "The mysterious smell is, if anything, worse at night."
        LocationId "diner", Night -> Just "The smell somehow persists even through the locked door."
        _, _ -> Nothing

storyContribution :: StoryContribution
storyContribution =
  { name: "Mystery Smell"
  , leads
  , outcomes: []
  , dialogueContributions:
      [ { dialogueId: mabelDialogueId, node: Just "mabel-smell", options: mabelSmellOptions }
      , { dialogueId: salDialogueId, node: Just "sal-kitchen", options: salKitchenOptions }
      , { dialogueId: salDialogueId, node: Just "sal-gossip", options: salGossipOptions }
      , { dialogueId: timmyDialogueId, node: Just "timmy-tips", options: timmyTipsOptions }
      ]
  , starterRootDialogueContributions:
      [ { dialogueId: salDialogueId, options: salRootOptions }
      , { dialogueId: mabelDialogueId, options: mabelRootOptions }
      ]
  , rootDialogueContributions: []
  , alwaysVisibleLocationContributions: []
  , locationContributions:
      [ { locationId: parkId, options: parkLocationOptions }
      , { locationId: townSquareId, options: townSquareLocationOptions }
      , { locationId: dinerId, options: dinerLocationOptions }
      ]
  , locationDescriptionContributions:
      [ { describe: mysterySmellLocationDescription }
      ]
  , noticeboardLeads:
      [ "Lead: Residents report a persistent mystery smell near Town Square." ]
  }
