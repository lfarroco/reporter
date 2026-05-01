module Game.Data.Stories.GnomeTheft where

import Prelude

import Data.Foldable (any, elem)
import Data.Maybe (Maybe(..))
import Game.API (Lead, LeadId(..), LeadType(..), GameState, Hypothesis, HypothesisId(..), LocationId(..), OptionAction(..), PlayerOption, StoryDimension(..), Support(..), TimeOfDay(..), leadGate, trustGate)
import Game.Data.Ids (antiquesDealerDialogueId, groundskeeperDialogueId, mabelDialogueId, parkId, playerOfficeId, salDialogueId, timmyDialogueId)
import Game.Data.Items (cameraItemId)
import Game.Data.Stories.Options (backAndLeave, eitherOption, option, optionsWhen)
import Game.Data.Types (StoryContribution)

gnomeTheftHypothesisId :: HypothesisId
gnomeTheftHypothesisId = HypothesisId "gnome-theft"

groundskeeperDidItHypothesisId :: HypothesisId
groundskeeperDidItHypothesisId = HypothesisId "gnome-theft-groundskeeper"

antiquesDealerDidItHypothesisId :: HypothesisId
antiquesDealerDidItHypothesisId = HypothesisId "gnome-theft-antiques-dealer"

hypotheses :: Array Hypothesis
hypotheses =
  [ { id: gnomeTheftHypothesisId
    , description: "Someone is systematically stealing garden gnomes from the park"
    }
  , { id: groundskeeperDidItHypothesisId
    , description: "Bea the groundskeeper stole the gnomes"
    }
  , { id: antiquesDealerDidItHypothesisId
    , description: "Otto the antiques dealer stole the gnomes for resale"
    }
  ]

missingGnomesLeadId :: LeadId
missingGnomesLeadId = LeadId "missing-gnomes"

wheelbarrowTracksLeadId :: LeadId
wheelbarrowTracksLeadId = LeadId "wheelbarrow-tracks"

timmySuspiciousFigureLeadId :: LeadId
timmySuspiciousFigureLeadId = LeadId "timmy-suspicious-figure"

gnomePhotoLeadId :: LeadId
gnomePhotoLeadId = LeadId "gnome-photo"

mabelSuspectsGroundskeeperLeadId :: LeadId
mabelSuspectsGroundskeeperLeadId = LeadId "mabel-suspects-groundskeeper"

salSuspectsAntiquesDealerLeadId :: LeadId
salSuspectsAntiquesDealerLeadId = LeadId "sal-suspects-antiques-dealer"

groundskeeperAlibiLeadId :: LeadId
groundskeeperAlibiLeadId = LeadId "groundskeeper-alibi"

groundskeeperMissingCartLeadId :: LeadId
groundskeeperMissingCartLeadId = LeadId "groundskeeper-missing-cart"

antiquesDealerPaintLeadId :: LeadId
antiquesDealerPaintLeadId = LeadId "antiques-dealer-paint"

antiquesDealerLedgerLeadId :: LeadId
antiquesDealerLedgerLeadId = LeadId "antiques-dealer-ledger"

missingGnomesLead :: Lead
missingGnomesLead =
  { id: missingGnomesLeadId
  , description: "Three garden gnomes vanished from Memorial Park overnight. Mabel described the scene as 'a crime against whimsy.'"
  , leadType: InterviewLead
  , reliability: 0.8
  , falseLead: false
  , restricted: false
  , source: "Mabel"
  , sourceDialogueId: Just mabelDialogueId
  , relatedTo: [ gnomeTheftHypothesisId ]
  , dimensions: [ WhatDimension, WhenDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

wheelbarrowTracksLead :: Lead
wheelbarrowTracksLead =
  { id: wheelbarrowTracksLeadId
  , description: "Fresh wheelbarrow tracks lead away from the empty gnome pedestals, heading toward the marina road."
  , leadType: ObservationLead
  , reliability: 0.75
  , falseLead: false
  , restricted: false
  , source: "Memorial Park"
  , sourceDialogueId: Nothing
  , relatedTo: [ gnomeTheftHypothesisId ]
  , dimensions: [ HowDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

timmySuspiciousFigureLead :: Lead
timmySuspiciousFigureLead =
  { id: timmySuspiciousFigureLeadId
  , description: "Timmy claims he saw a figure in a trenchcoat wheeling 'something lumpy' past the park at night."
  , leadType: InterviewLead
  , reliability: 0.4
  , falseLead: false
  , restricted: false
  , source: "Timmy"
  , sourceDialogueId: Just timmyDialogueId
  , relatedTo: [ gnomeTheftHypothesisId ]
  , dimensions: [ WhoDimension, WhenDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

gnomePhotoLead :: Lead
gnomePhotoLead =
  { id: gnomePhotoLeadId
  , description: "A photo of the empty gnome pedestals shows fresh scrape marks and a single tiny hat left behind."
  , leadType: PhotoLead
  , reliability: 0.85
  , falseLead: false
  , restricted: false
  , source: "Memorial Park"
  , sourceDialogueId: Nothing
  , relatedTo: [ gnomeTheftHypothesisId ]
  , dimensions: [ WhatDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

mabelSuspectsGroundskeeperLead :: Lead
mabelSuspectsGroundskeeperLead =
  { id: mabelSuspectsGroundskeeperLeadId
  , description: "Mabel insists Bea is the culprit because she 'always has a wheelbarrow and too much access to gnome-adjacent infrastructure.'"
  , leadType: InterviewLead
  , reliability: 0.35
  , falseLead: true
  , restricted: false
  , source: "Mabel"
  , sourceDialogueId: Just mabelDialogueId
  , relatedTo: [ groundskeeperDidItHypothesisId ]
  , dimensions: [ WhoDimension, HowDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

salSuspectsAntiquesDealerLead :: Lead
salSuspectsAntiquesDealerLead =
  { id: salSuspectsAntiquesDealerLeadId
  , description: "Sal says Otto has been asking if anyone is selling 'vintage lawn statuary' and paid cash for a hand truck last week."
  , leadType: InterviewLead
  , reliability: 0.6
  , falseLead: false
  , restricted: false
  , source: "Sal"
  , sourceDialogueId: Just salDialogueId
  , relatedTo: [ antiquesDealerDidItHypothesisId ]
  , dimensions: [ WhoDimension, WhatDimension, HowDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

groundskeeperAlibiLead :: Lead
groundskeeperAlibiLead =
  { id: groundskeeperAlibiLeadId
  , description: "Bea shows you greenhouse irrigation logs stamped at 2:47 AM and 3:02 AM, placing her at the park greenhouse during the theft window."
  , leadType: InterviewLead
  , reliability: 0.8
  , falseLead: false
  , restricted: false
  , source: "Bea"
  , sourceDialogueId: Just groundskeeperDialogueId
  , relatedTo: [ groundskeeperDidItHypothesisId ]
  , dimensions: [ WhoDimension, WhenDimension ]
  , supportsOrContradicts: Refutes
  , reactions: []
  }

groundskeeperMissingCartLead :: Lead
groundskeeperMissingCartLead =
  { id: groundskeeperMissingCartLeadId
  , description: "Bea reports her small maintenance cart vanished the same night as the gnomes and reappeared near the marina alley with blue ceramic dust in it."
  , leadType: InterviewLead
  , reliability: 0.7
  , falseLead: false
  , restricted: false
  , source: "Bea"
  , sourceDialogueId: Just groundskeeperDialogueId
  , relatedTo: [ antiquesDealerDidItHypothesisId ]
  , dimensions: [ WhatDimension, WhenDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

antiquesDealerPaintLead :: Lead
antiquesDealerPaintLead =
  { id: antiquesDealerPaintLeadId
  , description: "Otto's loading gloves have pale blue ceramic paint flecks that match scrape marks on the empty park pedestals."
  , leadType: ObservationLead
  , reliability: 0.85
  , falseLead: false
  , restricted: false
  , source: "Otto"
  , sourceDialogueId: Just antiquesDealerDialogueId
  , relatedTo: [ antiquesDealerDidItHypothesisId ]
  , dimensions: [ WhoDimension, WhatDimension, HowDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

antiquesDealerLedgerLead :: Lead
antiquesDealerLedgerLead =
  { id: antiquesDealerLedgerLeadId
  , description: "Otto's resale ledger contains a crossed-out line item: '3 painted dwarf figures, pickup before dawn, no questions.'"
  , leadType: ObservationLead
  , reliability: 0.9
  , falseLead: false
  , restricted: false
  , source: "Otto"
  , sourceDialogueId: Just antiquesDealerDialogueId
  , relatedTo: [ antiquesDealerDidItHypothesisId ]
  , dimensions: [ WhoDimension, WhatDimension, WhenDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

leads :: Array Lead
leads =
  [ missingGnomesLead
  , wheelbarrowTracksLead
  , timmySuspiciousFigureLead
  , gnomePhotoLead
  , mabelSuspectsGroundskeeperLead
  , salSuspectsAntiquesDealerLead
  , groundskeeperAlibiLead
  , groundskeeperMissingCartLead
  , antiquesDealerPaintLead
  , antiquesDealerLedgerLead
  ]

gnomeTheftResolved :: GameState -> Boolean
gnomeTheftResolved state = "Gnome Theft" `elem` state.resolvedStories

gnomeTheftStarted :: GameState -> Boolean
gnomeTheftStarted state =
  gnomeTheftResolved state || any (\lead -> lead.id `elem` state.discoveredLeads) leads

mabelGnomesOptions :: GameState -> Array PlayerOption
mabelGnomesOptions state =
  if gnomeTheftResolved state then
    [ option "ask if the gnomes are back" (SpeakAction "All three are back where they belong, and I have started a rotating neighborhood watch. We take whimsy security seriously now.")
    , option "ask how she's marking the occasion" (SpeakAction "I commissioned tiny nameplates for each pedestal. If this town forgets again, I will remind it loudly.")
    ]
      <> backAndLeave "Justice for whimsy, at last."
  else
    optionsWhen
      (trustGate mabelDialogueId 0.6 state)
      [ option "ask about the missing gnomes" (SpeakAndDiscoverLeadAction "Three gnomes. GONE. Gerald, Beatrice, and Little Felipe. They were the heart and soul of this park. I've filed a police report, but Officer Dan just laughed. LAUGHED. This is a crime against whimsy and I will NOT rest until justice is served." missingGnomesLeadId)
      ]
      <> [ option "ask who she suspects" (SpeakAndDiscoverLeadAction "Bea had access, tools, and those carts. You tell me who else could move three gnomes before sunrise! This is groundskeeper-adjacent behavior." mabelSuspectsGroundskeeperLeadId)
         , option "ask about the park" (SpeakAction "This park used to be the jewel of the community. Now look at it. Empty pedestals everywhere. It's like a tiny crime scene. A TINY crime scene!")
         , option "ask if she saw anything suspicious" (SpeakAction "I go to bed at 8:30 sharp. But I heard wheelbarrow sounds at 3 AM last Tuesday. A WHEELBARROW. In the NIGHT. Who uses a wheelbarrow at 3 AM unless they're up to no good?")
         ]
      <> backAndLeave "There's more to this town than gnomes, unfortunately."

salGnomesOptions :: GameState -> Array PlayerOption
salGnomesOptions state =
  if gnomeTheftResolved state then
    [ option "ask if he still blames Otto" (SpeakAction "I blame fewer people these days. But Otto still gives me the kind of smile that makes me check my tip jar.")
    , option "ask what changed after the case" (SpeakAction "Folks started labeling their lawn art and locking sheds. Great for security, bad for spontaneous whimsy.")
    ]
      <> backAndLeave "At least nobody's smuggling dwarves anymore."
  else
    [ option "ask who he suspects" (SpeakAndDiscoverLeadAction "Otto. Easy. Guy keeps asking around for 'collectible lawn statuary' like that's a normal phrase. Also bought a hand truck off me and paid in exact cash." salSuspectsAntiquesDealerLeadId)
    , option "ask if he saw anything that night" (SpeakAction "Didn't see the thief, but I heard metal wheels clattering toward the marina alley around 3-ish.")
    ]
      <> backAndLeave "If you crack it, I want exclusive pie-shop rights to the interview."

groundskeeperGnomesOptions :: GameState -> Array PlayerOption
groundskeeperGnomesOptions state =
  if gnomeTheftResolved state then
    [ option "ask if she forgave the rumors" (SpeakAction "Mostly. I got an apology card and a seed packet, so we're making progress.")
    , option "ask how park security changed" (SpeakAction "We added lock brackets to each pedestal and a neighborhood watch rota. Decorative, but effective.")
    ]
      <> backAndLeave "Now if you'll excuse me, these begonias won't deadhead themselves."
  else
    [ option "ask where she was during the theft" (SpeakAndDiscoverLeadAction "In the greenhouse fixing the irrigation timer. Look: stamped logs, 2:47 and 3:02 AM. I was wrist-deep in muddy valves, not stealing gnomes." groundskeeperAlibiLeadId)
    , option "ask about her wheelbarrow" (SpeakAndDiscoverLeadAction "My maintenance cart went missing that same night and turned up by the marina alley with blue ceramic dust in it. Someone borrowed my gear for the job." groundskeeperMissingCartLeadId)
    ]
      <> backAndLeave "Please print the part where I'm innocent in large, legible letters."

antiquesDealerGnomesOptions :: GameState -> Array PlayerOption
antiquesDealerGnomesOptions state =
  if gnomeTheftResolved state then
    [ option "ask if business recovered" (SpeakAction "I'm operating under strict bookkeeping now. Apparently 'trust me' is no longer acceptable documentation.")
    , option "ask what he learned" (SpeakAction "Never underestimate how attached people are to tiny ceramic faces.")
    ]
      <> backAndLeave "I have absolutely no interest in garden statuary anymore."
  else
    [ option "ask about paint on his gloves" (SpeakAndDiscoverLeadAction "It's probably warehouse paint. Or boat paint. Lots of paints around here. Very common paint situation." antiquesDealerPaintLeadId)
    , option "ask to see his resale ledger" (SpeakAndDiscoverLeadAction "That line? 'Three painted dwarf figures, pickup before dawn.' It's crossed out, so technically it never happened." antiquesDealerLedgerLeadId)
    ]
      <> backAndLeave "We're done here unless you're buying a very legal grandfather clock."

timmyGnomesOptions :: GameState -> Array PlayerOption
timmyGnomesOptions state =
  if gnomeTheftResolved state then
    [ option "ask about his follow-up" (SpeakAction "Headline update: 'Gnomes Recovered, Community Demands Better Tiny-Statue Security.' I'm adding charts.")
    , option "ask if he closed the case board" (SpeakAction "I moved the yarn board to my archive wall. That's right, I have an archive wall now.")
    ]
      <> backAndLeave "Case closed. Until the sequel."
  else
    [ option "ask what he saw at the park" (SpeakAndDiscoverLeadAction "Okay so I was doing late-night surveillance — my mom thinks I'm at astronomy club — and I SAW someone. Trenchcoat. Wheelbarrow. Something lumpy in it. I couldn't see their face but they were definitely up to something. My journalistic instincts were TINGLING." timmySuspiciousFigureLeadId)
    , option "ask about his investigation" (SpeakAction "I've been building a case. I call it 'Operation: Gnome Alone.' I have a suspect board in my room with yarn connecting things. My mom says it's 'concerning' but she doesn't understand investigative journalism.")
    ]
      <> backAndLeave "The gnome story is going to be HUGE. Front page of the Gazette for sure."

parkLocationOptions :: GameState -> Array PlayerOption
parkLocationOptions state =
  if gnomeTheftResolved state then
    [ option "inspect the restored gnome row" (SpeakAction "Gerald, Beatrice, and Little Felipe are back on their pedestals, now bolted down with almost comical seriousness.")
    , option "read Mabel's new park sign" (SpeakAction "A hand-painted sign reads: 'These gnomes are monitored by citizens, journalists, and righteous fury.'")
    ]
  else
    [ option "examine the empty gnome pedestals" (SpeakAction "Three stone pedestals sit in a row. Each has a clean outline where a gnome once stood, surrounded by a thin ring of undisturbed moss. Whoever took them was surprisingly careful — or had a lot of practice.")
    , option "look at the wheelbarrow tracks" (SpeakAndDiscoverLeadAction "Fresh tracks cut through the grass, leading from the empty pedestals toward the marina road. The ruts are deep — whatever was in that wheelbarrow was heavier than it looked." wheelbarrowTracksLeadId)
    ]
      <> optionsWhen
          (cameraItemId `elem` state.inventory && not (gnomeTheftStarted state))
          [ option "photograph the empty gnome pedestals" (UseCameraAction "You snap a photo of the empty pedestals. The scrape marks and a single tiny gnome hat left behind tell a sad, absurd story." gnomePhotoLeadId)
          ]

parkAlwaysVisibleOptions :: GameState -> Array PlayerOption
parkAlwaysVisibleOptions state =
  optionsWhen
    (not (gnomeTheftResolved state) && gnomeTheftStarted state && cameraItemId `elem` state.inventory)
    [ option "photograph the empty gnome pedestals" (UseCameraAction "You snap a photo of the empty pedestals. The scrape marks and a single tiny gnome hat left behind tell a sad, absurd story." gnomePhotoLeadId)
    ]

playerOfficeLocationOptions :: GameState -> Array PlayerOption
playerOfficeLocationOptions state =
  if gnomeTheftResolved state then
    []
  else
    optionsWhen
      (not (leadGate missingGnomesLeadId state))
      [ option "sort old tip envelopes" (SpeakAndDiscoverLeadAction "An unsigned envelope on your desk mentions 'late-night wheelbarrow traffic near Memorial Park' in all-caps red ink." missingGnomesLeadId)
      ]

mabelRootOptions :: GameState -> Array PlayerOption
mabelRootOptions state =
  optionsWhen
    (gnomeTheftResolved state || leadGate missingGnomesLeadId state)
    [ eitherOption
        (gnomeTheftResolved state)
        (option "ask about the recovered gnomes" (SetDialogueNodeAction "mabel-gnomes" "Recovered and accounted for. Finally, a civilized question."))
        (option "ask about the garden gnomes" (SetDialogueNodeAction "mabel-gnomes" "The gnomes! Oh, the poor gnomes. Sit down, this is going to take a while."))
    ]

timmyRootOptions :: GameState -> Array PlayerOption
timmyRootOptions state =
  if gnomeTheftResolved state then
    [ option "ask about the gnome case follow-up" (SetDialogueNodeAction "timmy-gnomes" "Case file closed, follow-up ongoing. Ask your post-case questions.")
    ]
  else if leadGate missingGnomesLeadId state || trustGate timmyDialogueId 0.6 state then
    [ option "ask about the gnome theft" (SetDialogueNodeAction "timmy-gnomes" "THE GNOMES! Finally someone is taking this case as seriously as I am. I've been on this since day one. Well, day three. I was sick on days one and two.")
    ]
  else
    []

salRootOptions :: GameState -> Array PlayerOption
salRootOptions state =
  [ eitherOption
      (gnomeTheftResolved state)
      (option "ask about post-case diner gossip" (SetDialogueNodeAction "sal-gnomes" "Case is over, but the diner archive remains open."))
      (option "ask who Sal suspects in the gnome case" (SetDialogueNodeAction "sal-gnomes" "Now THIS is a story I can help with."))
  ]

groundskeeperRootOptions :: GameState -> Array PlayerOption
groundskeeperRootOptions state =
  [ eitherOption
      (gnomeTheftResolved state)
      (option "ask about park security after the case" (SetDialogueNodeAction "groundskeeper-gnomes" "Happy to discuss repairs, rumors, and vindication."))
      (option "ask about the missing gnomes investigation" (SetDialogueNodeAction "groundskeeper-gnomes" "Good. Ask direct questions and maybe people stop side-eyeing me."))
  ]

antiquesDealerRootOptions :: GameState -> Array PlayerOption
antiquesDealerRootOptions state =
  [ eitherOption
      (gnomeTheftResolved state)
      (option "ask about his post-case inventory" (SetDialogueNodeAction "antiques-dealer-gnomes" "Everything in stock is documented now. Ask your follow-up."))
      (option "ask about his connection to the missing gnomes" (SetDialogueNodeAction "antiques-dealer-gnomes" "Connection? Strong word. But fine, ask."))
  ]

gnomeTheftLocationDescription :: GameState -> Maybe String
gnomeTheftLocationDescription state@{ location, timeOfDay }
  | not (gnomeTheftResolved state) = Nothing
  | otherwise =
      case location.id, timeOfDay, "Mystery Smell" `elem` state.resolvedStories of
        LocationId "park", Day, true -> Just "A modest park with a gazebo, two benches, and a neatly restored row of garden gnomes. Their pedestals now have fresh bolts and hand-painted nameplates. The air is finally clean, and the park feels like itself again."
        LocationId "park", Night, true -> Just "The park is quiet under the streetlight. The recovered gnomes stand watch from their pedestals, and the sewer vent no longer floods the path with odor."
        LocationId "park", Day, false -> Just "A modest park with a gazebo, two benches, and a restored row of garden gnomes. Their return has become local legend, even if a faint odor still drifts in from Town Square."
        LocationId "park", Night, false -> Just "The park is still and dark, but the gnomes are back in place. The sewer vent nearby still gurgles now and then, carrying a stubborn trace of odor."
        _, _, _ -> Nothing

storyContribution :: StoryContribution
storyContribution =
  { name: "Gnome Theft"
  , hypotheses
  , leads
  , dialogueContributions:
      [ { dialogueId: mabelDialogueId, node: Just "mabel-gnomes", options: mabelGnomesOptions }
      , { dialogueId: timmyDialogueId, node: Just "timmy-gnomes", options: timmyGnomesOptions }
      , { dialogueId: salDialogueId, node: Just "sal-gnomes", options: salGnomesOptions }
      , { dialogueId: groundskeeperDialogueId, node: Just "groundskeeper-gnomes", options: groundskeeperGnomesOptions }
      , { dialogueId: antiquesDealerDialogueId, node: Just "antiques-dealer-gnomes", options: antiquesDealerGnomesOptions }
      ]
    , starterRootDialogueContributions:
      [ { dialogueId: timmyDialogueId, options: timmyRootOptions }
      ]
  , rootDialogueContributions:
      [ { dialogueId: mabelDialogueId, options: mabelRootOptions }
      , { dialogueId: salDialogueId, options: salRootOptions }
      , { dialogueId: groundskeeperDialogueId, options: groundskeeperRootOptions }
      , { dialogueId: antiquesDealerDialogueId, options: antiquesDealerRootOptions }
      ]
    , alwaysVisibleLocationContributions:
      [ { locationId: parkId, options: parkAlwaysVisibleOptions }
      ]
  , locationContributions:
      [ { locationId: parkId, options: parkLocationOptions }
      , { locationId: playerOfficeId, options: playerOfficeLocationOptions }
      ]
    , locationDescriptionContributions:
      [ { describe: gnomeTheftLocationDescription }
      ]
  , noticeboardLeads:
      [ "Lead: Garden gnomes reported missing from Memorial Park." ]
  }