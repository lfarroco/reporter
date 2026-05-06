module Game.API.Trust
  ( addReputationEvent
  , addUniqueDialogueId
  , adjustAllTrust
  , adjustCredibility
  , adjustTrust
  , adjustTrustWithReason
  , clampCredibility
  , credibilityGate
  , depletePatience
  , formatSignedReputationDelta
  , formatSignedTenth
  , isAtOrBelowZero
  , leadGate
  , patienceFor
  , reputationPercent
  , setPatienceEntry
  , setTrust
  , sourceDialogueIds
  , startingPatience
  , storyResolved
  , timeGate
  , trustFor
  , trustGate
  )
  where

import Prelude

import Data.Array as Array
import Data.Int as Int
import Data.Foldable (elem)
import Data.Maybe (Maybe(..))
import Game.API.Types (DialogueId, GameState, Lead, LeadId, NPCTrust, TimeOfDay)

clampTrust :: Number -> Number
clampTrust trust = max 0.0 (min 1.0 trust)

clampCredibility :: Number -> Number
clampCredibility credibility = max 0.0 (min 1.0 credibility)

isAtOrBelowZero :: Number -> Boolean
isAtOrBelowZero value = value <= 1.0e-9

trustFor :: DialogueId -> GameState -> Number
trustFor dialogueId { npcTrust } =
  case Array.find (\entry -> entry.dialogueId == dialogueId) npcTrust of
    Just entry -> entry.trust
    Nothing -> 0.5

setTrust :: DialogueId -> Number -> Array NPCTrust -> Array NPCTrust
setTrust dialogueId trust npcTrust =
  let
    nextEntry = { dialogueId, trust: clampTrust trust }
  in
    case Array.findIndex (\entry -> entry.dialogueId == dialogueId) npcTrust of
      Just index -> Array.updateAt index nextEntry npcTrust # case _ of
        Just updated -> updated
        Nothing -> npcTrust
      Nothing -> npcTrust <> [ nextEntry ]

adjustTrust :: DialogueId -> Number -> GameState -> GameState
adjustTrust dialogueId delta state =
  let
    nextTrust = trustFor dialogueId state + delta
  in
    state { npcTrust = setTrust dialogueId nextTrust state.npcTrust }

addReputationEvent :: DialogueId -> Number -> String -> GameState -> GameState
addReputationEvent dialogueId delta reason state =
  if delta == 0.0 then
    state
  else
    state { reputationEvents = state.reputationEvents <> [ { dialogueId, delta, reason } ] }

adjustTrustWithReason :: DialogueId -> Number -> String -> GameState -> GameState
adjustTrustWithReason dialogueId requestedDelta reason state =
  let
    before = trustFor dialogueId state
    withTrust = adjustTrust dialogueId requestedDelta state
    after = trustFor dialogueId withTrust
  in
    addReputationEvent dialogueId (after - before) reason withTrust

adjustCredibility :: Number -> GameState -> GameState
adjustCredibility delta state =
  state { credibility = clampCredibility (state.credibility + delta) }

adjustAllTrust :: Number -> GameState -> GameState
adjustAllTrust delta state =
  state
    { npcTrust =
        map
          (\entry -> entry { trust = clampTrust (entry.trust + delta) })
          state.npcTrust
    }

addUniqueDialogueId :: DialogueId -> Array DialogueId -> Array DialogueId
addUniqueDialogueId dialogueId dialogueIds =
  if elem dialogueId dialogueIds then dialogueIds else dialogueIds <> [ dialogueId ]

sourceDialogueIds :: Array Lead -> Array DialogueId
sourceDialogueIds leads =
  Array.foldl
    (\acc lead ->
      case lead.sourceDialogueId of
        Just dialogueId -> addUniqueDialogueId dialogueId acc
        Nothing -> acc
    )
    []
    leads

-- | Returns starting patience for an NPC based on current trust level.
startingPatience :: Number -> Int
startingPatience trust
  | trust >= 0.7 = 120
  | trust >= 0.4 = 100
  | otherwise = 80

-- | Returns remaining patience for the given NPC, defaulting to trust-derived starting value.
patienceFor :: DialogueId -> GameState -> Int
patienceFor dialogueId state =
  case Array.find (\entry -> entry.dialogueId == dialogueId) state.npcPatience of
    Just entry -> entry.patience
    Nothing -> startingPatience (trustFor dialogueId state)

setPatienceEntry :: DialogueId -> Int -> Array { dialogueId :: DialogueId, patience :: Int } -> Array { dialogueId :: DialogueId, patience :: Int }
setPatienceEntry dialogueId patience npcPatience =
  let nextEntry = { dialogueId, patience }
  in
    case Array.findIndex (\entry -> entry.dialogueId == dialogueId) npcPatience of
      Just index -> Array.updateAt index nextEntry npcPatience # case _ of
        Just updated -> updated
        Nothing -> npcPatience
      Nothing -> npcPatience <> [ nextEntry ]

-- | Deducts `cost` patience from the given NPC.
depletePatience :: DialogueId -> Int -> GameState -> GameState
depletePatience dialogueId cost state =
  let next = patienceFor dialogueId state - cost
  in state { npcPatience = setPatienceEntry dialogueId next state.npcPatience }

-- | Returns true when the player's trust with the NPC meets the threshold.
trustGate :: DialogueId -> Number -> GameState -> Boolean
trustGate dialogueId minTrust state = trustFor dialogueId state >= minTrust

-- | Returns true when player credibility meets the threshold.
credibilityGate :: Number -> GameState -> Boolean
credibilityGate minCredibility state = state.credibility >= minCredibility

-- | Returns true when the player has discovered the given lead.
leadGate :: LeadId -> GameState -> Boolean
leadGate leadId state = elem leadId state.discoveredLeads

-- | Returns true when the named story has been resolved.
storyResolved :: String -> GameState -> Boolean
storyResolved storyName state = elem storyName state.resolvedStories

-- | Returns true when the current time of day matches.
timeGate :: TimeOfDay -> GameState -> Boolean
timeGate requiredTime state = state.timeOfDay == requiredTime

reputationPercent :: DialogueId -> GameState -> Int
reputationPercent dialogueId state =
  Int.round (trustFor dialogueId state * 100.0)

formatSignedTenth :: Number -> String
formatSignedTenth value =
  let
    rounded = Int.toNumber (Int.round (value * 10.0)) / 10.0
    sign = if rounded > 0.0 then "+" else ""
  in
    sign <> show rounded

formatSignedReputationDelta :: Number -> String
formatSignedReputationDelta delta =
  let
    points = Int.round (delta * 100.0)
    sign = if points > 0 then "+" else ""
  in
    sign <> show points
