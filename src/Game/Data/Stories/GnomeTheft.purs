module Game.Data.Stories.GnomeTheft
  ( timmyGnomesOptions
  , storyContribution
  )
  where

import Prelude

import Data.Foldable (any, elem)
import Data.Maybe (Maybe(..))
import Game.API (Lead, LeadId(..), LeadType(..), GameState, LocationId(..), OptionAction(..), PlayerOption, StoryDimension(..), StoryOutcome, Support(..), TimeOfDay(..), isActiveOutcome, leadGate, trustGate)
import Game.Data.Ids (forestId, groundskeeperDialogueId, mabelDialogueId, parkId, playerOfficeId, salDialogueId, timmyDialogueId)
import Game.Data.Items (cameraItemId)
import Game.Data.Stories.Options (backAndLeave, eitherOption, option, optionsWhen)
import Game.Data.Types (StoryContribution)

{-
Gnome Theft Story

This chapter is intentionally strange and unresolved.
The gnomes are not stolen for profit and there is no confirmed culprit yet.
Instead, the mystery is about discovering that someone (or something) moved the
missing park gnomes into the forest and arranged them in a deliberate inward-
facing circle.

The investigation tone should feel playful, eerie, and local: neighbors trade
rumors, witnesses share partial details, and the player gathers small clues
that point away from a normal theft motive.

For now, the story resolves around finding and documenting the circle rather
than naming who did it. A future follow-up can add the culprit path once this
atmosphere-first version is fully playtested.
-}

missingGnomesLead :: Lead
missingGnomesLead =
  { id: LeadId "missing-gnomes"
  , description: "Three garden gnomes vanished from Memorial Park overnight. Mabel calls it a cultural emergency."
  , leadType: InterviewLead
  , restricted: false
  , source: "Mabel"
  , sourceDialogueId: Just mabelDialogueId
  , dimensions: [ WhatDimension, WhenDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

parkDragMarksLead :: Lead
parkDragMarksLead =
  { id: LeadId "park-drag-marks"
  , description: "Scuffed grooves and snapped twigs run from the empty pedestals toward the treeline behind the park."
  , leadType: ObservationLead
  , restricted: false
  , source: "Memorial Park"
  , sourceDialogueId: Nothing
  , dimensions: [ HowDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

timmyLanternLead :: Lead
timmyLanternLead =
  { id: LeadId "timmy-lantern"
  , description: "Timmy saw lantern light bobbing near the forest path before dawn and heard ceramic clinking."
  , leadType: InterviewLead
  , restricted: false
  , source: "Timmy"
  , sourceDialogueId: Just timmyDialogueId
  , dimensions: [ WhenDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

gnomePhotoLead :: Lead
gnomePhotoLead =
  { id: LeadId "gnome-photo"
  , description: "A photo of the empty pedestals captures scrape lines and a trail of pine needles in fresh mud."
  , leadType: PhotoLead
  , restricted: false
  , source: "Memorial Park"
  , sourceDialogueId: Nothing
  , dimensions: [ WhatDimension, WhereDimension, HowDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

groundskeeperTreeLineLead :: Lead
groundskeeperTreeLineLead =
  { id: LeadId "groundskeeper-tree-line"
  , description: "The groundskeeper found disturbed soil and a path cut through low brush leading from the park to the old forest clearing."
  , leadType: InterviewLead
  , restricted: false
  , source: "Bea"
  , sourceDialogueId: Just groundskeeperDialogueId
  , dimensions: [ WhereDimension, HowDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

salForestRumorLead :: Lead
salForestRumorLead =
  { id: LeadId "sal-forest-rumor"
  , description: "Sal says late-night hikers keep reporting the missing little statues standing in a ring in the woods, facing inward."
  , leadType: InterviewLead
  , restricted: false
  , source: "Sal"
  , sourceDialogueId: Just salDialogueId
  , dimensions: [ WhatDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

forestCircleLead :: Lead
forestCircleLead =
  { id: LeadId "forest-circle"
  , description: "In a forest clearing, the missing gnomes are arranged in a perfect circle with their hats pointed inward, as if staged for a ritual nobody will admit to planning."
  , leadType: ObservationLead
  , restricted: false
  , source: "Forest"
  , sourceDialogueId: Nothing
  , dimensions: [ WhatDimension, WhereDimension, HowDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

forestCirclePhotoLead :: Lead
forestCirclePhotoLead =
  { id: LeadId "forest-circle-photo"
  , description: "A photo of the forest clearing captures all three gnomes in an inward-facing circle, with matching spacing and hat angles that suggest deliberate placement."
  , leadType: PhotoLead
  , restricted: false
  , source: "Forest"
  , sourceDialogueId: Nothing
  , dimensions: [ WhatDimension, WhereDimension, HowDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

mabelCirclePatternLead :: Lead
mabelCirclePatternLead =
  { id: LeadId "mabel-circle-pattern"
  , description: "Mabel notes that each gnome faces the center at matching angles, too precise to be random mischief."
  , leadType: InterviewLead
  , restricted: false
  , source: "Mabel"
  , sourceDialogueId: Just mabelDialogueId
  , dimensions: [ WhatDimension, HowDimension ]
  , supportsOrContradicts: Neutral
  , reactions: []
  }

-- Outcome-specific leads: only one will be discoverable per playthrough

groundskeeperJournalLead :: Lead
groundskeeperJournalLead =
  { id: LeadId "groundskeeper-journal"
  , description: "A dog-eared notebook in the maintenance shed shows measured circle sketches. The last entry reads: 'For Albert — he always said the park needed a proper circle.'"
  , leadType: DocumentLead
  , restricted: false
  , source: "Maintenance Shed"
  , sourceDialogueId: Just groundskeeperDialogueId
  , dimensions: [ WhoDimension, HowDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

gnomeWalkersLead :: Lead
gnomeWalkersLead =
  { id: LeadId "gnome-walkers"
  , description: "Sal names three regulars who visit on a monthly schedule — and who mentioned the forest clearing as a meeting spot the last time they came in."
  , leadType: InterviewLead
  , restricted: false
  , source: "Sal"
  , sourceDialogueId: Just salDialogueId
  , dimensions: [ WhoDimension, WhenDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

timmyDraftLead :: Lead
timmyDraftLead =
  { id: LeadId "timmy-draft"
  , description: "A crumpled draft in the park's bin is dated two days before the gnomes were reported missing. The headline reads: 'Local Reporter Discovers Mysterious Gnome Circle.' The byline is Timmy's."
  , leadType: DocumentLead
  , restricted: false
  , source: "Memorial Park"
  , sourceDialogueId: Nothing
  , dimensions: [ WhoDimension, WhenDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

-- Secondary corroboration leads: one per outcome, discovered via a different mechanic

mabelAlbertConfirmLead :: Lead
mabelAlbertConfirmLead =
  { id: LeadId "mabel-albert-confirm"
  , description: "Mabel identifies Albert as Bea's late husband, who spent years planning a circular arrangement for the park he called his 'unfinished design.'"
  , leadType: InterviewLead
  , restricted: false
  , source: "Mabel"
  , sourceDialogueId: Just mabelDialogueId
  , dimensions: [ WhoDimension, HowDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

gardenClubBadgeLead :: Lead
gardenClubBadgeLead =
  { id: LeadId "garden-club-badge"
  , description: "A laminated Garden Club Walking Group badge, half-buried at the edge of the gnome ring, has 'our spot' written on the back in permanent marker."
  , leadType: DocumentLead
  , restricted: false
  , source: "Forest"
  , sourceDialogueId: Nothing
  , dimensions: [ WhoDimension, WhereDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

timmyPressedLead :: Lead
timmyPressedLead =
  { id: LeadId "timmy-pressed"
  , description: "Confronted with the dated draft article, Timmy admits he staged the gnome circle himself, hoping the story would land him a front-page byline."
  , leadType: InterviewLead
  , restricted: false
  , source: "Timmy"
  , sourceDialogueId: Just timmyDialogueId
  , dimensions: [ WhoDimension, HowDimension ]
  , supportsOrContradicts: Supports
  , reactions: []
  }

outcomes :: Array StoryOutcome
outcomes =
  [ { id: "outcome-groundskeeper", specificLeads: [ groundskeeperJournalLead, mabelAlbertConfirmLead ] }
  , { id: "outcome-gnome-walkers", specificLeads: [ gnomeWalkersLead, gardenClubBadgeLead ] }
  , { id: "outcome-timmy-setup", specificLeads: [ timmyDraftLead, timmyPressedLead ] }
  ]

leads :: Array Lead
leads =
  [ missingGnomesLead
  , parkDragMarksLead
  , timmyLanternLead
  , gnomePhotoLead
  , groundskeeperTreeLineLead
  , salForestRumorLead
  , forestCircleLead
  , forestCirclePhotoLead
  , mabelCirclePatternLead
  ]

gnomeTheftResolved :: GameState -> Boolean
gnomeTheftResolved state = "Gnome Theft" `elem` state.resolvedStories

gnomeTheftStarted :: GameState -> Boolean
gnomeTheftStarted state =
  gnomeTheftResolved state || any (\lead -> lead.id `elem` state.discoveredLeads) leads

mabelGnomesOptions :: GameState -> Array PlayerOption
mabelGnomesOptions state =
  if gnomeTheftResolved state then
    [ option "ask whether the park feels normal again" (SpeakAction "Normal? Hardly. But we've moved from crisis to baffling civic folklore, which is an improvement.")
    , option "ask what she thinks the circle means" (SpeakAction "Meaning is above my pay grade. My job was to raise the alarm, and your job was to find them. Teamwork.")
    ]
      <> backAndLeave "No culprit, no confession, and somehow this still counts as closure."
  else
    optionsWhen
      (trustGate mabelDialogueId 0.6 state)
      [ option "ask about the missing gnomes" (SpeakAndDiscoverLeadAction "Three gnomes. GONE. Gerald, Beatrice, and Little Felipe. If this town has any remaining standards, we will find them before someone starts stealing birdbaths too." missingGnomesLead.id)
      ]
      <> [ option "ask what looked strange at the scene" (SpeakAction "The pedestals were clean, not smashed. Whoever moved them treated this like choreography.")
         , option "ask what she needs from your reporting" (SpeakAction "Facts, photos, and zero lazy jokes. This is whimsy journalism at its highest stakes.")
         ]
      <> optionsWhen
          (leadGate forestCircleLead.id state)
          [ option "ask about the gnome circle pattern" (SpeakAndDiscoverLeadAction "The circle is precise: equal spacing, all hats angled inward. That's arrangement, not random dumping." mabelCirclePatternLead.id)
          ]
      <> optionsWhen
          (isActiveOutcome "Gnome Theft" "outcome-groundskeeper" state && leadGate groundskeeperJournalLead.id state && not (leadGate mabelAlbertConfirmLead.id state))
          [ option "ask if she knew anyone named Albert at the park" (SpeakAndDiscoverLeadAction "Mabel's expression softens. 'Albert? That was Bea's husband. Passed two winters ago. He spent years planning some circular arrangement for the park — called it his unfinished design. Never got to finish it.'" mabelAlbertConfirmLead.id)
          ]
      <> backAndLeave "Follow the evidence, not the gossip."

salGnomesOptions :: GameState -> Array PlayerOption
salGnomesOptions state =
  if gnomeTheftResolved state then
    [ option "ask if diner gossip settled down" (SpeakAction "Not settled, exactly. The theory menu just got longer and weirder.")
    , option "ask if anyone confessed" (SpeakAction "Nope. Everyone swears they only saw shadows and heard ceramic clinks.")
    ]
      <> backAndLeave "Mystery thrives, pie still sells."
  else
    [ option "ask what rumors he's hearing" (SpeakAndDiscoverLeadAction "Night hikers keep saying the missing gnomes are standing in a ring in the woods. Sounds ridiculous, which is exactly why I believe it." salForestRumorLead.id)
    , option "ask if anyone was selling gnomes" (SpeakAction "No market chatter. If this was resale, someone forgot to do the resale part.")
    ]
      <> optionsWhen
          (isActiveOutcome "Gnome Theft" "outcome-gnome-walkers" state && gnomeTheftStarted state && not (leadGate gnomeWalkersLead.id state))
          [ option "ask if any regulars mentioned the clearing" (SpeakAndDiscoverLeadAction "Sal taps the counter. 'Now that you ask — the Hendersons, old Pete, and Marge. All three mentioned that spot last time. All three were in that Tuesday.'" gnomeWalkersLead.id)
          ]
      <> backAndLeave "If you solve it, I get first quote rights."

groundskeeperGnomesOptions :: GameState -> Array PlayerOption
groundskeeperGnomesOptions state =
  if gnomeTheftResolved state then
    [ option "ask how the park changed" (SpeakAction "I've reinforced the pedestals, but honestly I still check the treeline whenever the wind shifts.")
    , option "ask if she found more traces" (SpeakAction "Nothing new. Just the same old path into the forest and too many questions.")
    ]
      <> backAndLeave "At least people stopped accusing random neighbors."
  else
    [ option "ask what she found near the pedestals" (SpeakAndDiscoverLeadAction "Fresh drag marks, pine needles, and cut brush. The line runs straight to an old forest clearing." groundskeeperTreeLineLead.id)
    , option "ask whether she suspects someone" (SpeakAction "I suspect weirdness. That's all the evidence supports right now.")
    ]
      <> optionsWhen
          (isActiveOutcome "Gnome Theft" "outcome-groundskeeper" state && gnomeTheftStarted state && not (leadGate groundskeeperJournalLead.id state))
          [ option "ask to see the maintenance shed records" (SpeakAndDiscoverLeadAction "She hesitates, then unlocks the shed. On the workbench sits a worn journal full of garden arrangement sketches, the last entry circled twice." groundskeeperJournalLead.id)
          ]
      <> backAndLeave "If you head into the woods, bring a light."

timmyGnomesOptions :: GameState -> Array PlayerOption
timmyGnomesOptions state =
  if gnomeTheftResolved state then
    [ option "ask about his final headline" (SpeakAction "'Gnomes Located in Forest Ring; Motive Unknown.' It's concise, haunting, and very me.")
    , option "ask if he's still investigating" (SpeakAction "Always. But now it's less crime board and more folklore desk.")
    ]
      <> backAndLeave "Case sort of closed. Vibes fully open."
  else
    [ option "ask what he saw before dawn" (SpeakAndDiscoverLeadAction "Lantern light in the treeline. Ceramic clink-clink sounds. Then silence. It was either ritual staging or the world's most committed prank." timmyLanternLead.id)
    , option "ask where to start looking" (SpeakAction "Take the park path and check the woods. If anything spooky happened, it happened past the treeline.")
    ]
      <> optionsWhen
          (isActiveOutcome "Gnome Theft" "outcome-timmy-setup" state && leadGate timmyDraftLead.id state && not (leadGate timmyPressedLead.id state))
          [ option "confront Timmy about the draft article's date" (SpeakAndDiscoverLeadAction "Timmy goes quiet for a long second. 'Okay. I moved them. I thought if someone found the circle, it'd be front page. I figured it might as well be me who set it up.' He stares at his sneakers." timmyPressedLead.id)
          ]
      <> backAndLeave "If you find them, call me before you call anyone else."

parkLocationOptions :: GameState -> Array PlayerOption
parkLocationOptions state =
  if gnomeTheftResolved state then
    [ option "inspect the now-empty pedestals" (SpeakAction "The pedestals remain empty, but someone has tied tiny ribbons where the gnomes used to stand.")
    , option "read the temporary park notice" (SpeakAction "A laminated notice reads: 'The gnomes were found in the forest. Please do not rearrange additional lawn art.'")
    ]
  else
    [ option "examine the empty gnome pedestals" (SpeakAction "Three stone pedestals sit in a row with clean outlines where the gnomes once stood. The scene feels staged rather than chaotic.")
    , option "inspect disturbed ground near the treeline" (SpeakAndDiscoverLeadAction "In the mud behind the pedestals, you find drag grooves mixed with pine needles leading toward the forest path." parkDragMarksLead.id)
    ]
      <> optionsWhen
          (cameraItemId `elem` state.inventory && not (gnomeTheftStarted state))
          [ option "photograph the empty gnome pedestals" (UseCameraAction "You photograph the pedestals and catch scrape lines plus fresh pine debris in the frame." gnomePhotoLead.id)
          ]
      <> optionsWhen
          (isActiveOutcome "Gnome Theft" "outcome-timmy-setup" state && gnomeTheftStarted state && not (leadGate timmyDraftLead.id state))
          [ option "search the park waste bins" (SpeakAndDiscoverLeadAction "Wedged under a crisp wrapper: a balled-up article draft, dated two days before the gnomes were reported missing. The byline is Timmy's." timmyDraftLead.id)
          ]

forestHiddenOptions :: GameState -> Array PlayerOption
forestHiddenOptions state =
  if gnomeTheftResolved state then
    [ option "inspect the forest clearing" (SpeakAction "The clearing is quiet now, but the ring marks where the gnomes stood remain pressed into the soil.")
    , option "photograph the forest clearing" (UseCameraAction "You photograph the circular clearing where the gnomes stood. The composition makes the arrangement look intentional rather than accidental." forestCirclePhotoLead.id)
    ]
  else
    optionsWhen
      (gnomeTheftStarted state)
      [ option "follow snapped branches to a hidden clearing" (SpeakAndDiscoverLeadAction "Beyond a bend in the path, you find all three missing gnomes arranged in a perfect circle, facing inward like tiny witnesses in a silent meeting." forestCircleLead.id)
      ]
      <> optionsWhen
          (cameraItemId `elem` state.inventory && leadGate forestCircleLead.id state)
          [ option "photograph the gnome circle" (UseCameraAction "You frame the ring of gnomes from above and take the shot. The inward-facing poses make the scene feel deliberate and unsettling." forestCirclePhotoLead.id)
          ]
      <> optionsWhen
          (isActiveOutcome "Gnome Theft" "outcome-gnome-walkers" state && leadGate gnomeWalkersLead.id state && not (leadGate gardenClubBadgeLead.id state) && state.timeOfDay == Night)
          [ option "search the clearing perimeter carefully" (SpeakAndDiscoverLeadAction "Crouching at the edge of the gnome ring, you find a laminated badge half-buried in pine needles. It reads: 'Garden Club Monthly Walk — Members Only.' On the back, in permanent marker: 'our spot.'" gardenClubBadgeLead.id)
          ]

parkAlwaysVisibleOptions :: GameState -> Array PlayerOption
parkAlwaysVisibleOptions state =
  optionsWhen
    (not (gnomeTheftResolved state) && gnomeTheftStarted state && cameraItemId `elem` state.inventory)
    [ option "photograph the empty gnome pedestals" (UseCameraAction "You photograph the pedestals and catch scrape lines plus fresh pine debris in the frame." gnomePhotoLead.id)
    ]

playerOfficeLocationOptions :: GameState -> Array PlayerOption
playerOfficeLocationOptions state =
  if gnomeTheftResolved state then
    []
  else
    optionsWhen
      (not (leadGate missingGnomesLead.id state))
      [ option "sort old tip envelopes" (SpeakAndDiscoverLeadAction "An unsigned envelope mentions missing garden gnomes and a lantern seen near Memorial Park before dawn." missingGnomesLead.id)
      ]

mabelRootOptions :: GameState -> Array PlayerOption
mabelRootOptions state =
  optionsWhen
    (gnomeTheftResolved state || leadGate missingGnomesLead.id state)
    [ eitherOption
        (gnomeTheftResolved state)
        (option "ask about the forest-circle aftermath" (SetDialogueNodeAction "mabel-gnomes" "You found them in a circle, and somehow that is both reassuring and alarming."))
        (option "ask about the garden gnomes" (SetDialogueNodeAction "mabel-gnomes" "The gnomes are missing and morale is collapsing. Ask quickly, then investigate."))
    ]

timmyRootOptions :: GameState -> Array PlayerOption
timmyRootOptions state =
  if gnomeTheftResolved state then
    [ option "ask about the forest-circle follow-up" (SetDialogueNodeAction "timmy-gnomes" "Follow-up file is open. Weirdness beat remains active.")
    ]
  else if leadGate missingGnomesLead.id state || trustGate timmyDialogueId 0.6 state then
    [ option "ask about the gnome theft" (SetDialogueNodeAction "timmy-gnomes" "The gnome case is real, ongoing, and objectively iconic.")
    ]
  else
    []

salRootOptions :: GameState -> Array PlayerOption
salRootOptions state =
  optionsWhen
    (gnomeTheftResolved state || leadGate missingGnomesLead.id state)
    [ eitherOption
        (gnomeTheftResolved state)
        (option "ask about post-case diner gossip" (SetDialogueNodeAction "sal-gnomes" "Post-case chatter is thriving. Ask away."))
        (option "ask what Sal heard about the gnomes" (SetDialogueNodeAction "sal-gnomes" "You want rumors with receipts? Pull up a stool."))
    ]

groundskeeperRootOptions :: GameState -> Array PlayerOption
groundskeeperRootOptions state =
  optionsWhen
    (gnomeTheftResolved state || leadGate missingGnomesLead.id state)
    [ eitherOption
        (gnomeTheftResolved state)
        (option "ask about park repairs after the case" (SetDialogueNodeAction "groundskeeper-gnomes" "Repairs are mostly done. The mystery part is less done."))
        (option "ask about the missing gnomes investigation" (SetDialogueNodeAction "groundskeeper-gnomes" "If you're investigating, start with the ground. It always remembers."))
    ]

gnomeTheftLocationDescription :: GameState -> Maybe String
gnomeTheftLocationDescription state@{ location, timeOfDay }
  | not (gnomeTheftResolved state) = Nothing
  | otherwise =
      case location.id, timeOfDay, "Mystery Smell" `elem` state.resolvedStories of
        LocationId "park", Day, true -> Just "The pedestals are still empty, but the panic is gone. A posted notice points curious visitors toward the now-infamous forest clearing."
        LocationId "park", Night, true -> Just "At night the empty pedestals look less tragic and more ceremonial, as if the park itself expects the gnomes to remain in their forest circle."
        LocationId "park", Day, false -> Just "The park feels calmer than before, even with the pedestals empty. Most conversations now end with someone saying, 'Have you seen the circle?'"
        LocationId "park", Night, false -> Just "The park is quiet, and the missing gnome pedestals glow under the lamp like placeholders for a story that refuses to end neatly."
        LocationId "forest", Day, _ -> Just "In the clearing, faint impressions in the dirt trace where the gnomes stood in a deliberate ring."
        LocationId "forest", Night, _ -> Just "Moonlight catches the circular clearing where the gnomes were arranged, turning the whole site into an unsettling little stage."
        _, _, _ -> Nothing

storyContribution :: StoryContribution
storyContribution =
  { name: "Gnome Theft"
  , leads
  , outcomes
  , dialogueContributions:
      [ { dialogueId: mabelDialogueId, node: Just "mabel-gnomes", options: mabelGnomesOptions }
      , { dialogueId: timmyDialogueId, node: Just "timmy-gnomes", options: timmyGnomesOptions }
      , { dialogueId: salDialogueId, node: Just "sal-gnomes", options: salGnomesOptions }
      , { dialogueId: groundskeeperDialogueId, node: Just "groundskeeper-gnomes", options: groundskeeperGnomesOptions }
      ]
  , starterRootDialogueContributions:
      [ { dialogueId: timmyDialogueId, options: timmyRootOptions }
      ]
  , rootDialogueContributions:
      [ { dialogueId: mabelDialogueId, options: mabelRootOptions }
      , { dialogueId: salDialogueId, options: salRootOptions }
      , { dialogueId: groundskeeperDialogueId, options: groundskeeperRootOptions }
      ]
  , alwaysVisibleLocationContributions:
      [ { locationId: parkId, options: parkAlwaysVisibleOptions }
      ]
  , locationContributions:
      [ { locationId: parkId, options: parkLocationOptions }
      , { locationId: forestId, options: forestHiddenOptions }
      , { locationId: playerOfficeId, options: playerOfficeLocationOptions }
      ]
  , locationDescriptionContributions:
      [ { describe: gnomeTheftLocationDescription }
      ]
  , noticeboardLeads:
      [ "Lead: Garden gnomes reported missing from Memorial Park." ]
  }
