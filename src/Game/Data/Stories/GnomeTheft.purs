module Game.Data.Stories.GnomeTheft where

import Prelude

import Data.Foldable (elem)
import Data.Maybe (Maybe(..))
import Game.API (Lead, LeadId(..), LeadType(..), GameState, Hypothesis, HypothesisId(..), LocationId(..), OptionAction(..), PlayerOption, StoryDimension(..), Support(..), TimeOfDay(..), leadGate, trustGate)
import Game.Data.Ids (mabelDialogueId, parkId, playerOfficeId, timmyDialogueId)
import Game.Data.Items (cameraItemId)
import Game.Data.Stories.Options (backAndLeave, eitherOption, option, optionsWhen)
import Game.Data.Types (StoryContribution)

gnomeTheftHypothesisId :: HypothesisId
gnomeTheftHypothesisId = HypothesisId "gnome-theft"

hypotheses :: Array Hypothesis
hypotheses =
  [ { id: gnomeTheftHypothesisId
    , description: "Someone is systematically stealing garden gnomes from the park"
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
  }

leads :: Array Lead
leads =
  [ missingGnomesLead
  , wheelbarrowTracksLead
  , timmySuspiciousFigureLead
  , gnomePhotoLead
  ]

gnomeTheftResolved :: GameState -> Boolean
gnomeTheftResolved state = "Gnome Theft" `elem` state.resolvedStories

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
      <> [ option "ask about the park" (SpeakAction "This park used to be the jewel of the community. Now look at it. Empty pedestals everywhere. It's like a tiny crime scene. A TINY crime scene!")
         , option "ask if she saw anything suspicious" (SpeakAction "I go to bed at 8:30 sharp. But I heard wheelbarrow sounds at 3 AM last Tuesday. A WHEELBARROW. In the NIGHT. Who uses a wheelbarrow at 3 AM unless they're up to no good?")
         ]
      <> backAndLeave "There's more to this town than gnomes, unfortunately."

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
          (cameraItemId `elem` state.inventory)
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
      ]
    , starterRootDialogueContributions:
      [ { dialogueId: timmyDialogueId, options: timmyRootOptions }
      ]
  , rootDialogueContributions:
      [ { dialogueId: mabelDialogueId, options: mabelRootOptions }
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