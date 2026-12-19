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
  , description = "Residents have been complaining about a foul smell hanging over Town Square for three weeks."
  , source = "Town Square residents"
  , sourceDialogueId = Just mabelDialogueId
  , dimensions = [ WhatDimension, WhereDimension ]
  }

salGreaseTrapLead :: Lead
salGreaseTrapLead = baseLead
  { id = salGreaseTrapLeadId
  , description = "Sal admitted the diner's grease trap hasn't been serviced in six months, calling it 'seasoned.'"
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
  , description = "Sal insists the smell comes entirely from the old sewer system and has nothing to do with his kitchen."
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
    , option "ask who she credits" (SpeakAction "You did the legwork, and the town had to act. I already sent town hall a thank-you note along with a complaint about how long it took.")
    ]
      <> backAndLeave "What else do you want to know?"
  else
    [ option "ask about the smell" (SpeakAndDiscoverLeadAction "Don't get me started. It's been three weeks of breathing through my mouth. I've written fourteen letters to the council. Fourteen!" smellComplaintsLeadId)
    , option "ask who she thinks is responsible" (SpeakAction "Have you seen Sal's kitchen? I ordered the meatloaf there once in 2019 and swore off diners for a year.")
    ]
      <> backAndLeave "What else do you want to know?"

salKitchenOptions :: GameState -> Array PlayerOption
salKitchenOptions state =
  if mysterySmellResolved state then
    [ option "ask how the cleanup went" (SpeakAction "Yeah, okay, the kitchen needed work. The grease trap is on a regular service schedule now. Print that.")
    , option "ask how business is doing" (SpeakAction "Half the Tuesday meatloaf crowd came back already. Turns out people like breathing while they eat.")
    ]
      <> backAndLeave "Anyway, pull up a stool anytime."
  else
    [ option "ask about the smell" (SpeakAndDiscoverLeadAction "That smell? One hundred percent the old sewer system. My kitchen is spotless. Mostly spotless. Either way, it's the sewer." salBlamesSewerLeadId)
    ]
      <> optionsWhen
          (trustGate salDialogueId 0.6 state)
          [ option "ask about the grease trap" (SpeakAndDiscoverLeadAction "Look, the grease trap is fine. Six months without service just means it's properly seasoned. You can't rush flavor." salGreaseTrapLeadId)
          ]
      <> [ repeatableIpLeadQuestion
            "press Sal on the health inspection"
            2
            "The inspector stopped by twice while I was in the middle of reorganizing the kitchen. Bad timing, that's all."
            healthInspectionPostponedLeadId
         ]
      <> backAndLeave "Anything else, or can I pour you some coffee?"

salGossipOptions :: GameState -> Array PlayerOption
salGossipOptions _ =
  [ option "ask what people are saying" (SpeakAction "Everyone's got a theory. Mabel's writing letters to the council, Timmy keeps trying to interview my dishwasher, and half the town hall crowd stopped ordering the Tuesday meatloaf.")
  , option "ask about the Tuesday regulars" (SpeakAction "Used to pack the counter every Tuesday for the meatloaf special. Half of them vanished about a month ago, right when the smell rolled into the square. Pure coincidence.")
  ]
    <> backAndLeave "Anyway, what do I know? I just cook eggs."

timmyTipsOptions :: GameState -> Array PlayerOption
timmyTipsOptions state =
  optionsWhen
    (mysterySmellResolved state)
    [ option "ask for a follow-up column" (SpeakAction "My new headline is 'Town Finally Smells Normal.' Subheadline: 'Local diner finally cleans grease trap.'")
    ]
    <> optionsWhen
        (trustGate timmyDialogueId 0.5 state && leadGate smellComplaintsLeadId state)
        [ option "ask about the diner health inspection" (SpeakAndDiscoverLeadAction "My source (I can't say who, okay it's my mom) says the health inspector tried to visit Sal's twice and both times Sal claimed he was closed for renovations. There were customers sitting at the counter both times." healthInspectionPostponedLeadId)
        ]
    <> [ option "ask about the smell" (SpeakAndDiscoverLeadAction "I've been covering the smell for my column, 'Timmy's Hot Takes.' It's either Sal's kitchen or an ancient evil under the town. I was betting on the ancient evil, though my editor (that's also me) told me to stick to the diner." smellComplaintsLeadId)
       ]
    <> backAndLeave "Come find me if you want more scoops. Or ice cream. I have both."

parkLocationOptions :: GameState -> Array PlayerOption
parkLocationOptions state =
  optionsWhen
    (not (leadGate sewerVentOpenLeadId state))
    [ option "inspect the old sewer vent" (SpeakAndDiscoverLeadAction "An old iron sewer vent near the gazebo has its cover propped open with a stick. The smell is much stronger here, and the stick looks fresh." sewerVentOpenLeadId)
    ]

townSquareLocationOptions :: GameState -> Array PlayerOption
townSquareLocationOptions state =
  optionsWhen
    (not (leadGate smellComplaintsLeadId state))
    [ option "track odor reports around the square" (SpeakAndDiscoverLeadAction "You compare handwritten complaints pinned near the notice board. Most reports cluster around the diner corner and drift downwind across the square." smellComplaintsLeadId)
    ]

dinerLocationOptions :: GameState -> Array PlayerOption
dinerLocationOptions state =
  optionsWhen
    (not (leadGate salGreaseTrapLeadId state))
    [ option "inspect the diner back drain" (SpeakAndDiscoverLeadAction "Behind the diner, a clogged drain and an unserviced grease trap vent stink up the whole alley." salGreaseTrapLeadId)
    ]

salRootOptions :: GameState -> Array PlayerOption
salRootOptions state =
  [ eitherOption
      (mysterySmellResolved state)
      (option "ask about kitchen cleanup" (SetDialogueNodeAction "sal-kitchen" "Yeah, yeah, cleanup. Go ahead."))
      (option "ask about the kitchen" (SetDialogueNodeAction "sal-kitchen" "My kitchen is fine, alright? Ask what you want."))
  ]

mabelRootOptions :: GameState -> Array PlayerOption
mabelRootOptions state =
  [ eitherOption
      (mysterySmellResolved state)
      (option "ask if the square smells better" (SetDialogueNodeAction "mabel-smell" "Finally, a sensible question."))
      (option "ask about the mysterious smell" (SetDialogueNodeAction "mabel-smell" "Oh, the smell. Yes, let me tell you about the smell."))
  ]

mysterySmellLocationDescription :: GameState -> Maybe String
mysterySmellLocationDescription state@{ location, timeOfDay }
  | mysterySmellResolved state = Nothing
  | otherwise =
      case location.id, timeOfDay of
        LocationId "town-square", Day -> Just "A stale, sour smell hangs in the air."
        LocationId "town-square", Night -> Just "The sour smell feels even thicker after dark."
        LocationId "diner", Night -> Just "A stale kitchen smell lingers right outside the locked door."
        LocationId "park", Day -> Just "A faint whiff of the square's mystery smell drifts in on the breeze."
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
