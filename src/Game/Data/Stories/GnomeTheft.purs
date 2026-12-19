module Game.Data.Stories.GnomeTheft
  ( timmyGnomesOptions
  , storyContribution
  )
  where

import Prelude

import Data.Foldable (any, elem)
import Data.Maybe (Maybe(..))
import Game.API (Lead, LeadId(..), LeadType(..), GameState, LocationId(..), OptionAction(..), PlayerOption, StoryDimension(..), StoryOutcome, Support(..), TimeOfDay(..), isActiveOutcome, leadGate, storyResolved, trustGate)
import Game.Data.Ids (forestId, groundskeeperDialogueId, mabelDialogueId, parkId, playerOfficeId, salDialogueId, timmyDialogueId)
import Game.Data.Items (cameraItemId)
import Game.Data.Stories.Options (backAndLeave, baseLead, eitherOption, option, optionsWhen)
import Game.Data.Types (StoryContribution)

missingGnomesLead :: Lead
missingGnomesLead = baseLead
  { id = LeadId "missing-gnomes"
  , description = "Three garden gnomes vanished from Memorial Park overnight. Mabel calls it a cultural emergency."
  , source = "Mabel"
  , sourceDialogueId = Just mabelDialogueId
  , dimensions = [ WhatDimension, WhenDimension, WhereDimension ]
  }

parkDragMarksLead :: Lead
parkDragMarksLead = baseLead
  { id = LeadId "park-drag-marks"
  , description = "Scuffed grooves and snapped twigs run from the empty pedestals toward the treeline behind the park."
  , leadType = ObservationLead
  , source = "Memorial Park"
  , dimensions = [ HowDimension, WhereDimension ]
  }

timmyLanternLead :: Lead
timmyLanternLead = baseLead
  { id = LeadId "timmy-lantern"
  , description = "Timmy saw lantern light bobbing near the forest path before dawn and heard ceramic clinking."
  , source = "Timmy"
  , sourceDialogueId = Just timmyDialogueId
  , dimensions = [ WhenDimension, WhereDimension ]
  }

gnomePhotoLead :: Lead
gnomePhotoLead = baseLead
  { id = LeadId "gnome-photo"
  , description = "A photo of the empty pedestals captures scrape lines and a trail of pine needles in fresh mud."
  , leadType = PhotoLead
  , source = "Memorial Park"
  , dimensions = [ WhatDimension, WhereDimension, HowDimension ]
  }

groundskeeperTreeLineLead :: Lead
groundskeeperTreeLineLead = baseLead
  { id = LeadId "groundskeeper-tree-line"
  , description = "Bea found disturbed soil and a path cut through low brush leading from the park to the old forest clearing."
  , source = "Bea"
  , sourceDialogueId = Just groundskeeperDialogueId
  , dimensions = [ WhereDimension, HowDimension ]
  }

salForestRumorLead :: Lead
salForestRumorLead = baseLead
  { id = LeadId "sal-forest-rumor"
  , description = "Sal says late-night hikers keep reporting the missing statues standing in a ring in the woods, facing inward."
  , source = "Sal"
  , sourceDialogueId = Just salDialogueId
  , dimensions = [ WhatDimension, WhereDimension ]
  }

forestCircleLead :: Lead
forestCircleLead = baseLead
  { id = LeadId "forest-circle"
  , description = "In a forest clearing, the missing gnomes stand in an even circle with their hats pointed inward, placed there by hand."
  , leadType = ObservationLead
  , source = "Forest"
  , dimensions = [ WhatDimension, WhereDimension, HowDimension ]
  }

forestCirclePhotoLead :: Lead
forestCirclePhotoLead = baseLead
  { id = LeadId "forest-circle-photo"
  , description = "A photo of the forest clearing shows all three gnomes in an inward-facing ring at measured intervals."
  , leadType = PhotoLead
  , source = "Forest"
  , dimensions = [ WhatDimension, WhereDimension, HowDimension ]
  }

mabelCirclePatternLead :: Lead
mabelCirclePatternLead = baseLead
  { id = LeadId "mabel-circle-pattern"
  , description = "Mabel notes that each gnome faces the center at matching angles, too neat to be random vandalism."
  , source = "Mabel"
  , sourceDialogueId = Just mabelDialogueId
  , dimensions = [ WhatDimension, HowDimension ]
  , supportsOrContradicts = Neutral
  }

groundskeeperJournalLead :: Lead
groundskeeperJournalLead = baseLead
  { id = LeadId "groundskeeper-journal"
  , description = "A dog-eared notebook in the maintenance shed shows measured circle sketches. The last entry reads: 'For Albert — he always said the park needed a proper circle.'"
  , leadType = DocumentLead
  , source = "Maintenance Shed"
  , sourceDialogueId = Just groundskeeperDialogueId
  , dimensions = [ WhoDimension, HowDimension ]
  }

gnomeWalkersLead :: Lead
gnomeWalkersLead = baseLead
  { id = LeadId "gnome-walkers"
  , description = "Sal names three monthly regulars who mentioned meeting at the forest clearing last Tuesday."
  , source = "Sal"
  , sourceDialogueId = Just salDialogueId
  , dimensions = [ WhoDimension, WhenDimension ]
  }

timmyDraftLead :: Lead
timmyDraftLead = baseLead
  { id = LeadId "timmy-draft"
  , description = "A crumpled draft in the park's bin is dated two days before the gnomes were reported missing. The headline reads: 'Local Reporter Discovers Mysterious Gnome Circle.' The byline is Timmy's."
  , leadType = DocumentLead
  , source = "Memorial Park"
  , dimensions = [ WhoDimension, WhenDimension ]
  }

mabelAlbertConfirmLead :: Lead
mabelAlbertConfirmLead = baseLead
  { id = LeadId "mabel-albert-confirm"
  , description = "Mabel identifies Albert as Bea's late husband, who spent years sketching a circular garden layout for the park."
  , source = "Mabel"
  , sourceDialogueId = Just mabelDialogueId
  , dimensions = [ WhoDimension, HowDimension ]
  }

gardenClubBadgeLead :: Lead
gardenClubBadgeLead = baseLead
  { id = LeadId "garden-club-badge"
  , description = "A laminated Garden Club Walking Group badge, half-buried at the edge of the gnome ring, has 'our spot' written on the back in permanent marker."
  , leadType = DocumentLead
  , source = "Forest"
  , dimensions = [ WhoDimension, WhereDimension ]
  }

timmyPressedLead :: Lead
timmyPressedLead = baseLead
  { id = LeadId "timmy-pressed"
  , description = "Confronted with the dated draft article, Timmy admits he staged the gnome circle himself, hoping the story would land him a front-page byline."
  , source = "Timmy"
  , sourceDialogueId = Just timmyDialogueId
  , dimensions = [ WhoDimension, HowDimension ]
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
gnomeTheftResolved = storyResolved "Gnome Theft"

gnomeTheftStarted :: GameState -> Boolean
gnomeTheftStarted state =
  gnomeTheftResolved state || any (\lead -> lead.id `elem` state.discoveredLeads) leads

mabelGnomesOptions :: GameState -> Array PlayerOption
mabelGnomesOptions state =
  if gnomeTheftResolved state then
    [ option "ask whether the park feels normal again" (SpeakAction "Hardly normal, no. At least people stopped blaming each other at the grocery store.")
    , option "ask what she thinks of your story" (SpeakAction "Good work. I raised the alarm and you tracked it down. That's how a local paper is supposed to work.")
    ]
      <> backAndLeave "Well, at least it's in print now."
  else
    optionsWhen
      (trustGate mabelDialogueId 0.6 state)
      [ option "ask about the missing gnomes" (SpeakAndDiscoverLeadAction "Three gnomes, gone overnight! Gerald, Beatrice, and Little Felipe. If this town has any standards left, we'll find them before someone starts making off with the birdbaths too." missingGnomesLead.id)
      ]
      <> [ option "ask what looked strange at the scene" (SpeakAction "Not a single scratch on the pedestals. Whoever took them lifted them straight off and carried them out.")
         , option "ask what she needs from your reporting"
             (SpeakAction
               (if trustGate mabelDialogueId 0.6 state then
                 "Real reporting. Photos, witnesses, and no silly puns in the headline."
                else
                 "Real reporting, and proper press credentials so I know I'm talking to a journalist."))
         ]
      <> optionsWhen
          (leadGate forestCircleLead.id state)
          [ option "ask about the gnome circle pattern" (SpeakAndDiscoverLeadAction "Every single hat pointed straight at the middle at matching angles. Somebody lined them up on purpose." mabelCirclePatternLead.id)
          ]
      <> optionsWhen
          (isActiveOutcome "Gnome Theft" "outcome-groundskeeper" state && leadGate groundskeeperJournalLead.id state && not (leadGate mabelAlbertConfirmLead.id state))
          [ option "ask if she knew anyone named Albert at the park" (SpeakAndDiscoverLeadAction "Albert? That was Bea's husband. He passed two winters ago. Used to sketch out a circular garden arrangement for the park all the time, never got to finish it." mabelAlbertConfirmLead.id)
          ]
      <> backAndLeave "Stick to what you can verify."

salGnomesOptions :: GameState -> Array PlayerOption
salGnomesOptions state =
  if gnomeTheftResolved state then
    [ option "ask if diner gossip settled down" (SpeakAction "Not really. Everybody's still arguing over their eggs about it.")
    , option "ask how regulars took the story" (SpeakAction "Half the counter swears they saw it coming. The other half keeps glancing at their own front lawns.")
    ]
      <> backAndLeave "Same weird town, same pie."
  else
    [ option "ask what rumors he's hearing" (SpeakAndDiscoverLeadAction "Sounds crazy, sure, except two different hikers came in saying they saw the missing gnomes standing in a ring out in the woods." salForestRumorLead.id)
    , option "ask if anyone was selling gnomes" (SpeakAction "Nothing. Nobody's trying to fence ceramic gnomes at the flea market.")
    ]
      <> optionsWhen
          (isActiveOutcome "Gnome Theft" "outcome-gnome-walkers" state && leadGate forestCircleLead.id state && not (leadGate gnomeWalkersLead.id state))
          [ option "ask if any regulars mentioned the clearing" (SpeakAndDiscoverLeadAction "Now that you mention it, the Hendersons, old Pete, and Marge were all in here Tuesday talking about that clearing. They do some monthly walking group." gnomeWalkersLead.id)
          ]
      <> backAndLeave "If you crack it, let me read it before it hits the porch."

groundskeeperGnomesOptions :: GameState -> Array PlayerOption
groundskeeperGnomesOptions state =
  if gnomeTheftResolved state then
    [ option "ask how the park changed" (SpeakAction "I bolted down the remaining pedestals, though I still check the treeline whenever the wind picks up.")
    , option "ask if she found more traces" (SpeakAction "Nothing new. Just the same dirt path into the woods and a lot fewer sideways glances.")
    ]
      <> backAndLeave "At least people stopped blaming me."
  else
    [ option "ask what she found near the pedestals" (SpeakAndDiscoverLeadAction "Fresh drag marks, pine needles, and snapped brush. The trail runs straight toward the old forest clearing." groundskeeperTreeLineLead.id)
    , option "ask whether she suspects someone" (SpeakAction "No clue. Whoever did it knew the back trail, though.")
    ]
      <> optionsWhen
          (isActiveOutcome "Gnome Theft" "outcome-groundskeeper" state && gnomeTheftStarted state && not (leadGate groundskeeperJournalLead.id state))
          [ option "ask to see the maintenance shed records" (SpeakAndDiscoverLeadAction "She unlocks the shed without a word. On the workbench sits a worn notebook full of garden sketches, the last entry circled twice." groundskeeperJournalLead.id)
          ]
      <> backAndLeave "If you head into the woods, bring a flashlight."

timmyGnomesOptions :: GameState -> Array PlayerOption
timmyGnomesOptions state =
  if gnomeTheftResolved state then
    [ option "ask about his final headline" (SpeakAction "'Gnomes Found in Forest Ring; Town Reacts.' Short, punchy, and guaranteed to get Mrs. Patterson back on the mailing list.")
    , option "ask if he's still investigating" (SpeakAction "Always. Though after this week I might stick to cafeteria coverage for a bit.")
    ]
      <> backAndLeave "Well, that's one for the front page."
  else
    [ option "ask what he saw before dawn" (SpeakAndDiscoverLeadAction "I saw a lantern bobbing near the treeline and heard ceramic clinking together. No idea what they were up to out there, but they were carrying something heavy." timmyLanternLead.id)
    , option "ask where to start looking" (SpeakAction "Take the park path into the woods. Whatever happened, it went past the treeline.")
    ]
      <> optionsWhen
          (isActiveOutcome "Gnome Theft" "outcome-timmy-setup" state && leadGate timmyDraftLead.id state && not (leadGate timmyPressedLead.id state))
          [ option "confront Timmy about the draft article's date" (SpeakAndDiscoverLeadAction "Okay, look. I moved them. I figured if somebody found a mysterious ring of gnomes in the woods, it'd make the front page. I just wanted a real scoop." timmyPressedLead.id)
          ]
      <> backAndLeave "If you find them, tell me first."

parkLocationOptions :: GameState -> Array PlayerOption
parkLocationOptions state =
  if gnomeTheftResolved state then
    []
  else
    optionsWhen
      (not (leadGate parkDragMarksLead.id state))
      [ option "inspect disturbed ground near the treeline" (SpeakAndDiscoverLeadAction "In the mud behind the pedestals, you find drag grooves and pine needles leading toward the forest path." parkDragMarksLead.id)
      ]
      <> optionsWhen
          (isActiveOutcome "Gnome Theft" "outcome-timmy-setup" state && gnomeTheftStarted state && not (leadGate timmyDraftLead.id state))
          [ option "search the park waste bins" (SpeakAndDiscoverLeadAction "Under a crumpled chip bag sits a balled-up article draft dated two days before the gnomes went missing. Timmy's name is on the byline." timmyDraftLead.id)
          ]

forestHiddenOptions :: GameState -> Array PlayerOption
forestHiddenOptions state =
  if gnomeTheftResolved state then
    []
  else
    optionsWhen
      ((leadGate salForestRumorLead.id state || leadGate groundskeeperTreeLineLead.id state) && gnomeTheftStarted state && not (leadGate forestCircleLead.id state))
      [ option "follow snapped branches to a hidden clearing" (SpeakAndDiscoverLeadAction "Past a bend in the path, you find all three missing gnomes standing in an even circle, facing inward toward the middle of the clearing." forestCircleLead.id)
      ]
      <> optionsWhen
          (cameraItemId `elem` state.inventory && leadGate forestCircleLead.id state && not (leadGate forestCirclePhotoLead.id state))
          [ option "photograph the gnome circle" (UseCameraAction "You frame the ring of gnomes from above and snap a shot. All three face the center at even intervals." forestCirclePhotoLead.id)
          ]
      <> optionsWhen
          (isActiveOutcome "Gnome Theft" "outcome-gnome-walkers" state && leadGate gnomeWalkersLead.id state && not (leadGate gardenClubBadgeLead.id state))
          [ option "search the clearing perimeter carefully" (SpeakAndDiscoverLeadAction "Half-buried in pine needles at the edge of the gnome ring sits a laminated badge: 'Garden Club Monthly Walk — Members Only.' On the back, written in marker: 'our spot.'" gardenClubBadgeLead.id)
          ]

parkAlwaysVisibleOptions :: GameState -> Array PlayerOption
parkAlwaysVisibleOptions state =
  optionsWhen
    (not (gnomeTheftResolved state) && gnomeTheftStarted state && cameraItemId `elem` state.inventory && not (leadGate gnomePhotoLead.id state))
    [ option "photograph the empty gnome pedestals" (UseCameraAction "You photograph the empty pedestals, catching scrape marks and pine needles in the mud." gnomePhotoLead.id)
    ]

playerOfficeLocationOptions :: GameState -> Array PlayerOption
playerOfficeLocationOptions state =
  if gnomeTheftResolved state then
    []
  else
    optionsWhen
      (not (leadGate missingGnomesLead.id state))
      [ option "sort old tip envelopes" (SpeakAndDiscoverLeadAction "An unsigned envelope mentions missing garden gnomes and a lantern spotted near Memorial Park before dawn." missingGnomesLead.id)
      ]

mabelRootOptions :: GameState -> Array PlayerOption
mabelRootOptions state =
  [ eitherOption
      (gnomeTheftResolved state)
      (option "ask about the forest-circle aftermath" (SetDialogueNodeAction "mabel-gnomes" "So they really were out in the woods the whole time."))
      (option "ask about the garden gnomes" (SetDialogueNodeAction "mabel-gnomes" "Three gnomes gone overnight. Ask what you need and go look for them."))
  ]

timmyRootOptions :: GameState -> Array PlayerOption
timmyRootOptions state =
  if gnomeTheftResolved state then
    [ option "ask about the forest-circle follow-up" (SetDialogueNodeAction "timmy-gnomes" "I've already started drafting a follow-up for the Gazette.")
    ]
  else if gnomeTheftStarted state || trustGate timmyDialogueId 0.6 state then
    [ option "ask about the gnome theft" (SetDialogueNodeAction "timmy-gnomes" "Oh, the missing gnomes? I've been tracking that since before breakfast.")
    ]
  else
    []

salRootOptions :: GameState -> Array PlayerOption
salRootOptions state =
  optionsWhen
    (gnomeTheftStarted state)
    [ eitherOption
        (gnomeTheftResolved state)
        (option "ask about post-case diner gossip" (SetDialogueNodeAction "sal-gnomes" "People are still talking about it at the counter. Go ahead."))
        (option "ask what Sal heard about the gnomes" (SetDialogueNodeAction "sal-gnomes" "Ask away. Everybody's been talking about those statues all morning."))
    ]

groundskeeperRootOptions :: GameState -> Array PlayerOption
groundskeeperRootOptions state =
  [ eitherOption
      (gnomeTheftResolved state)
      (option "ask about park repairs after the case" (SetDialogueNodeAction "groundskeeper-gnomes" "The pedestals are bolted down now, at least."))
      (option "ask about the missing gnomes investigation" (SetDialogueNodeAction "groundskeeper-gnomes" "If you want to know where they went, look behind the pedestals."))
  ]

gnomeTheftLocationDescription :: GameState -> Maybe String
gnomeTheftLocationDescription state@{ location, timeOfDay }
  | not (gnomeTheftResolved state) = Nothing
  | otherwise =
      case location.id, timeOfDay, "Mystery Smell" `elem` state.resolvedStories of
        LocationId "park", Day, true -> Just "The pedestals are still empty, though the panic has faded. A small sign points curious walkers toward the forest clearing."
        LocationId "park", Night, true -> Just "Under the streetlight, the empty pedestals look almost tidy now that everyone knows where the gnomes ended up."
        LocationId "park", Day, false -> Just "The park feels calmer now. Passersby keep asking each other if they've walked out to see the clearing."
        LocationId "park", Night, false -> Just "The empty pedestals sit quietly under the streetlight."
        LocationId "forest", Day, _ -> Just "Faint circular marks in the dirt show where the gnomes stood."
        LocationId "forest", Night, _ -> Just "Moonlight falls across the clearing where the gnomes stood in a ring."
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
      , { dialogueId: mabelDialogueId, options: mabelRootOptions }
      , { dialogueId: groundskeeperDialogueId, options: groundskeeperRootOptions }
      ]
  , rootDialogueContributions:
      [ { dialogueId: salDialogueId, options: salRootOptions }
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
