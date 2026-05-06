module Game.API.Scoring where

import Prelude

import Data.Array as Array
import Data.Foldable (elem)
import Data.Int as Int
import Data.Maybe (Maybe(..))
import Game.API.Types (GameState, Lead, LeadBoost, LeadId, LeadType(..), StoryOutcome, Support(..))

clampPercent :: Number -> Number
clampPercent value = max 0.0 (min 100.0 value)

isLowConfidencePublish :: Number -> Number -> Boolean
isLowConfidencePublish truth completeness =
  truth < 0.5 && completeness < 0.5

publishRiskLabel :: Number -> Number -> String
publishRiskLabel truth completeness
  | truth >= 0.8 && completeness >= 0.7 = "low"
  | truth >= 0.6 && completeness >= 0.5 = "medium"
  | otherwise = "high"

truthScore :: Array Lead -> Number
truthScore leads =
  if Array.null leads then
    0.0
  else
    let
      total = Array.foldl (\acc lead -> acc + leadTruthContribution lead) 0.0 leads
    in
      total / Int.toNumber (Array.length leads)

leadTruthContribution :: Lead -> Number
leadTruthContribution lead =
  case lead.supportsOrContradicts of
    Supports -> 1.0
    Neutral -> 0.6
    Refutes -> 0.4

completenessScore :: Array Lead -> Number
completenessScore leads =
  if Array.null leads then
    0.0
  else
    let
      coveredDimensions =
        Array.foldl
          (\acc lead ->
            Array.foldl
              (\accInner dimension ->
                if elem dimension accInner then accInner else accInner <> [ dimension ]
              )
              acc
              lead.dimensions
          )
          []
          leads
    in
      Int.toNumber (Array.length coveredDimensions) / 5.0

coveredDimensionCount :: Array Lead -> Int
coveredDimensionCount leads =
  let
    coveredDimensions =
      Array.foldl
        (\acc lead ->
          Array.foldl
            (\accInner dimension ->
              if elem dimension accInner then accInner else accInner <> [ dimension ]
            )
            acc
            lead.dimensions
        )
        []
        leads
  in
    Array.length coveredDimensions

leadBoostFor :: LeadId -> GameState -> Number
leadBoostFor leadId state =
  case Array.find (\entry -> entry.leadId == leadId) state.leadBoosts of
    Just entry -> entry.boost
    Nothing -> 0.0

setLeadBoost :: LeadId -> Number -> Array LeadBoost -> Array LeadBoost
setLeadBoost leadId boost leadBoosts =
  let
    nextEntry = { leadId, boost }
  in
    case Array.findIndex (\entry -> entry.leadId == leadId) leadBoosts of
      Just index -> Array.updateAt index nextEntry leadBoosts # case _ of
        Just updated -> updated
        Nothing -> leadBoosts
      Nothing -> leadBoosts <> [ nextEntry ]

leadBoostCap :: Number
leadBoostCap = 15.0

leadBoostDelta :: Number -> Int -> Number
leadBoostDelta currentBoost insightSpent
  | insightSpent <= 0 = 0.0
  | currentBoost < 5.0 = Int.toNumber insightSpent * 5.0
  | currentBoost < 10.0 = Int.toNumber insightSpent * 3.0
  | otherwise = Int.toNumber insightSpent * 1.5

boostedLeadScore :: GameState -> Lead -> Number
boostedLeadScore state lead =
  min 100.0 (leadInformationPercent lead + leadBoostFor lead.id state)

leadInformationPercent :: Lead -> Number
leadInformationPercent lead =
  clampPercent (baseByType + supportAdjustment)
  where
  baseByType = case lead.leadType of
    DocumentLead -> 95.0
    PhotoLead -> 90.0
    ObservationLead -> 80.0
    InterviewLead -> 70.0

  supportAdjustment = case lead.supportsOrContradicts of
    Supports -> 10.0
    Neutral -> 0.0
    Refutes -> -15.0

informationScore :: GameState -> Array Lead -> Number
informationScore state leads =
  if Array.null leads then
    0.0
  else
    let
      total = Array.foldl (\acc lead -> acc + boostedLeadScore state lead) 0.0 leads
    in
      total / Int.toNumber (Array.length leads)

-- | For stories with multiple outcomes, override supportsOrContradicts for leads
-- | that belong to an inactive outcome (they become Refutes for scoring purposes).
outcomeAdjustedLeads :: String -> GameState -> Array StoryOutcome -> Array Lead -> Array Lead
outcomeAdjustedLeads storyName state outcomes leads =
  case Array.find (\e -> e.storyName == storyName) state.activeStoryOutcomes of
    Nothing -> leads
    Just { outcomeId } ->
      let
        wrongOutcomeLeadIds =
          Array.concatMap
            (\o -> if o.id == outcomeId then [] else map _.id o.specificLeads)
            outcomes
      in
        map
          (\lead ->
            if elem lead.id wrongOutcomeLeadIds then lead { supportsOrContradicts = Refutes }
            else lead
          )
          leads

