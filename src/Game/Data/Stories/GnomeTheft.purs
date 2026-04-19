module Game.Data.Stories.GnomeTheft where

import Prelude

import Data.Foldable (elem)
import Data.Maybe (Maybe(..))
import Game.API (Fact, FactId(..), FactType(..), GameState, Hypothesis, HypothesisId(..), OptionAction(..), PlayerOption, StoryDimension(..), Support(..), trustGate)
import Game.Data.Ids (mabelDialogueId, parkId, timmyDialogueId)
import Game.Data.Items (cameraItemId)
import Game.Data.Types (StoryContribution)

gnomeTheftHypothesisId :: HypothesisId
gnomeTheftHypothesisId = HypothesisId "gnome-theft"

hypotheses :: Array Hypothesis
hypotheses =
  [ { id: gnomeTheftHypothesisId
    , description: "Someone is systematically stealing garden gnomes from the park"
    }
  ]

missingGnomesFactId :: FactId
missingGnomesFactId = FactId "missing-gnomes"

wheelbarrowTracksFactId :: FactId
wheelbarrowTracksFactId = FactId "wheelbarrow-tracks"

timmySuspiciousFigureFactId :: FactId
timmySuspiciousFigureFactId = FactId "timmy-suspicious-figure"

gnomePhotoFactId :: FactId
gnomePhotoFactId = FactId "gnome-photo"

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

facts :: Array Fact
facts =
  [ missingGnomesFact
  , wheelbarrowTracksFact
  , timmySuspiciousFigureFact
  , gnomePhotoFact
  ]

mabelGnomesOptions :: GameState -> Array PlayerOption
mabelGnomesOptions state =
  (if trustGate mabelDialogueId 0.6 state then
      [ { label: "ask about the missing gnomes", action: SpeakAndDiscoverFactAction "Three gnomes. GONE. Gerald, Beatrice, and Little Felipe. They were the heart and soul of this park. I've filed a police report, but Officer Dan just laughed. LAUGHED. This is a crime against whimsy and I will NOT rest until justice is served." missingGnomesFactId } ]
    else
      [])
    <> [ { label: "ask about the park", action: SpeakAction "This park used to be the jewel of the community. Now look at it. Empty pedestals everywhere. It's like a tiny crime scene. A TINY crime scene!" }
       , { label: "ask if she saw anything suspicious", action: SpeakAction "I go to bed at 8:30 sharp. But I heard wheelbarrow sounds at 3 AM last Tuesday. A WHEELBARROW. In the NIGHT. Who uses a wheelbarrow at 3 AM unless they're up to no good?" }
       , { label: "back to broader questions", action: ClearDialogueNodeAction "There's more to this town than gnomes, unfortunately." }
       , { label: "leave conversation", action: EndDialogueAction }
       ]

timmyGnomesOptions :: GameState -> Array PlayerOption
timmyGnomesOptions _ =
  [ { label: "ask what he saw at the park", action: SpeakAndDiscoverFactAction "Okay so I was doing late-night surveillance — my mom thinks I'm at astronomy club — and I SAW someone. Trenchcoat. Wheelbarrow. Something lumpy in it. I couldn't see their face but they were definitely up to something. My journalistic instincts were TINGLING." timmySuspiciousFigureFactId }
  , { label: "ask about his investigation", action: SpeakAction "I've been building a case. I call it 'Operation: Gnome Alone.' I have a suspect board in my room with yarn connecting things. My mom says it's 'concerning' but she doesn't understand investigative journalism." }
  , { label: "back to broader questions", action: ClearDialogueNodeAction "The gnome story is going to be HUGE. Front page of the Gazette for sure." }
  , { label: "leave conversation", action: EndDialogueAction }
  ]

parkLocationOptions :: GameState -> Array PlayerOption
parkLocationOptions state =
  [ { label: "examine the empty gnome pedestals", action: SpeakAction "Three stone pedestals sit in a row. Each has a clean outline where a gnome once stood, surrounded by a thin ring of undisturbed moss. Whoever took them was surprisingly careful — or had a lot of practice." }
  , { label: "look at the wheelbarrow tracks", action: SpeakAndDiscoverFactAction "Fresh tracks cut through the grass, leading from the empty pedestals toward the marina road. The ruts are deep — whatever was in that wheelbarrow was heavier than it looked." wheelbarrowTracksFactId }
  ]
    <> (if cameraItemId `elem` state.inventory then
        [ { label: "photograph the empty gnome pedestals", action: UseCameraAction "You snap a photo of the empty pedestals. The scrape marks and a single tiny gnome hat left behind tell a sad, absurd story." gnomePhotoFactId } ]
      else
        [])

mabelRootOptions :: GameState -> Array PlayerOption
mabelRootOptions _ =
  [ { label: "ask about the garden gnomes", action: SetDialogueNodeAction "mabel-gnomes" "The gnomes! Oh, the poor gnomes. Sit down, this is going to take a while." }
  ]

timmyRootOptions :: GameState -> Array PlayerOption
timmyRootOptions _ =
  [ { label: "ask about the gnome theft", action: SetDialogueNodeAction "timmy-gnomes" "THE GNOMES! Finally someone is taking this case as seriously as I am. I've been on this since day one. Well, day three. I was sick on days one and two." }
  ]

storyContribution :: StoryContribution
storyContribution =
  { hypotheses
  , facts
  , dialogueContributions:
      [ { dialogueId: mabelDialogueId, node: Just "mabel-gnomes", options: mabelGnomesOptions }
      , { dialogueId: timmyDialogueId, node: Just "timmy-gnomes", options: timmyGnomesOptions }
      ]
  , rootDialogueContributions:
      [ { dialogueId: mabelDialogueId, options: mabelRootOptions }
      , { dialogueId: timmyDialogueId, options: timmyRootOptions }
      ]
  , locationContributions:
      [ { locationId: parkId, options: parkLocationOptions }
      ]
  , noticeboardLeads:
      [ "Lead: Garden gnomes reported missing from Memorial Park." ]
  }