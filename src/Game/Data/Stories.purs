module Game.Data.Stories where

import Prelude

import Data.Array as Array
import Data.Foldable (any, elem)
import Data.Maybe (Maybe(..))
import Game.API (DialogueId, Lead, LeadId, GameState, Hypothesis, LocationId(..), LocationSecret, PlayerOption, TimeOfDay(..))
import Game.Data.Characters (baseDialogueOptions)
import Game.Data.Locations (baseLocationOptions)
import Game.Data.Stories.GnomeTheft as GnomeTheft
import Game.Data.Stories.MarinaSmuggling as MarinaSmuggling
import Game.Data.Stories.MysterySmell as MysterySmell
import Game.Data.Types (DialogueContribution, LocationContribution, StoryContribution)

allStories :: Array StoryContribution
allStories =
  [ MarinaSmuggling.storyContribution
  , MysterySmell.storyContribution
  , GnomeTheft.storyContribution
  ]

allHypotheses :: Array Hypothesis
allHypotheses = Array.concatMap _.hypotheses allStories

allLeads :: Array Lead
allLeads = Array.concatMap _.leads allStories

allNoticeboardLeads :: Array String
allNoticeboardLeads = Array.concatMap _.noticeboardLeads allStories

compositeFindLead :: LeadId -> Maybe Lead
compositeFindLead leadId = Array.find (\lead -> lead.id == leadId) allLeads

storyDialogueContributions :: Array DialogueContribution
storyDialogueContributions = Array.concatMap _.dialogueContributions allStories

storyLocationContributions :: Array LocationContribution
storyLocationContributions =
  Array.concatMap _.locationContributions allStories

alwaysVisibleStoryLocationContributions :: Array LocationContribution
alwaysVisibleStoryLocationContributions =
  Array.concatMap _.alwaysVisibleLocationContributions allStories

storyLocationDescriptionContributions :: Array (GameState -> Maybe String)
storyLocationDescriptionContributions =
  Array.concatMap (_.locationDescriptionContributions >>> map _.describe) allStories

matchingDialogueContributions :: GameState -> DialogueId -> Array DialogueContribution
matchingDialogueContributions state dialogueId =
  Array.filter
    (\contribution -> contribution.dialogueId == dialogueId && contribution.node == state.activeDialogueNode)
    storyDialogueContributions

matchingLocationContributions :: GameState -> Array LocationContribution
matchingLocationContributions state =
  Array.filter (\contribution -> contribution.locationId == state.location.id) storyLocationContributions

matchingAlwaysVisibleLocationContributions :: GameState -> Array LocationContribution
matchingAlwaysVisibleLocationContributions state =
  Array.filter (\contribution -> contribution.locationId == state.location.id) alwaysVisibleStoryLocationContributions

locationSecretKey :: LocationId -> String -> String
locationSecretKey (LocationId locationId) label = locationId <> "|" <> label

toLocationSecrets :: LocationId -> Array PlayerOption -> Array LocationSecret
toLocationSecrets locationId options =
  map (\option -> { key: locationSecretKey locationId option.label, option }) options

storyRootDialogueContributions :: Array { dialogueId :: DialogueId, options :: GameState -> Array PlayerOption }
storyRootDialogueContributions = Array.concatMap _.rootDialogueContributions allStories

storyStarted :: StoryContribution -> GameState -> Boolean
storyStarted story state =
  story.name `elem` state.resolvedStories
    || any (\lead -> lead.id `elem` state.discoveredLeads) story.leads

matchingStarterRootDialogueContributions :: DialogueId -> StoryContribution -> Array { dialogueId :: DialogueId, options :: GameState -> Array PlayerOption }
matchingStarterRootDialogueContributions dialogueId story =
  Array.filter (\contribution -> contribution.dialogueId == dialogueId) story.starterRootDialogueContributions

matchingUnlockedRootDialogueContributions :: GameState -> DialogueId -> StoryContribution -> Array { dialogueId :: DialogueId, options :: GameState -> Array PlayerOption }
matchingUnlockedRootDialogueContributions state dialogueId story =
  if storyStarted story state then
    Array.filter (\contribution -> contribution.dialogueId == dialogueId) story.rootDialogueContributions
  else
    []

rootDialogueOptionsFor :: GameState -> DialogueId -> Array PlayerOption
rootDialogueOptionsFor state dialogueId =
  Array.concatMap
    (\story ->
      Array.concatMap (\contribution -> contribution.options state) (matchingStarterRootDialogueContributions dialogueId story)
        <> Array.concatMap (\contribution -> contribution.options state) (matchingUnlockedRootDialogueContributions state dialogueId story)
    )
    allStories

compositeDialogueOptions :: GameState -> DialogueId -> Array PlayerOption
compositeDialogueOptions state dialogueId =
  case state.activeDialogueNode of
    Nothing ->
      baseDialogueOptions state dialogueId <> rootDialogueOptionsFor state dialogueId
    Just _ -> Array.concatMap (\contribution -> contribution.options state) (matchingDialogueContributions state dialogueId)

compositeLocationOptions :: GameState -> Array PlayerOption
compositeLocationOptions state =
  baseLocationOptions state
    <> Array.concatMap (\contribution -> contribution.options state) (matchingAlwaysVisibleLocationContributions state)

baseLocationDescription :: GameState -> String
baseLocationDescription { location, timeOfDay } =
  case timeOfDay of
    Day -> location.dayDescription
    Night -> location.nightDescription

compositeLocationDescription :: GameState -> String
compositeLocationDescription state =
  let
    baseDescription = baseLocationDescription state
    storySnippets = Array.mapMaybe (\describe -> describe state) storyLocationDescriptionContributions
  in
    Array.foldl (\description snippet -> description <> " " <> snippet) baseDescription storySnippets

compositeLocationSecrets :: GameState -> Array LocationSecret
compositeLocationSecrets state =
  Array.concatMap
    (\contribution -> toLocationSecrets contribution.locationId (contribution.options state))
    (matchingLocationContributions state)