module Game.API.Scoring where

import Prelude

import Data.Array as Array
import Data.Foldable (elem)
import Data.Int as Int
import Data.Maybe (Maybe(..))
import Game.API.Types (GameState, HypothesisId, Lead, LeadBoost, LeadId, Support(..))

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
      total =
        Array.foldl
          (\acc lead ->
            if lead.falseLead then
              acc
            else
              acc + lead.reliability
          )
          0.0
          leads
    in
      total / Int.toNumber (Array.length leads)

coherenceScore :: Array Lead -> Number
coherenceScore leads =
  if Array.null leads then
    0.0
  else
    let
      allHypotheses =
        Array.foldl
          (\acc lead ->
            Array.foldl
              (\accInner hypothesisId ->
                if elem hypothesisId accInner then accInner else accInner <> [ hypothesisId ]
              )
              acc
              lead.relatedTo
          )
          []
          leads

      maxCount =
        Array.foldl
          (\acc hypothesisId ->
            let
              count = Array.length (Array.filter (\lead -> elem hypothesisId lead.relatedTo) leads)
            in
              if count > acc then count else acc
          )
          0
          allHypotheses
    in
      Int.toNumber maxCount / Int.toNumber (Array.length leads)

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
  min 100.0 (lead.reliability * 100.0 + leadBoostFor lead.id state)

informationScore :: GameState -> Array Lead -> Number
informationScore state leads =
  if Array.null leads then
    0.0
  else
    let
      total = Array.foldl (\acc lead -> acc + boostedLeadScore state lead) 0.0 leads
    in
      total / Int.toNumber (Array.length leads)

hypothesisConfidence :: Array Lead -> HypothesisId -> Number
hypothesisConfidence discoveredLeads hypothesisId =
  let
    relatedLeads =
      Array.filter (\lead -> elem hypothesisId lead.relatedTo) discoveredLeads

    supportSum =
      Array.foldl
        (\acc lead ->
          case lead.supportsOrContradicts of
            Supports -> acc + lead.reliability
            _ -> acc
        )
        0.0
        relatedLeads

    refuteSum =
      Array.foldl
        (\acc lead ->
          case lead.supportsOrContradicts of
            Supports -> acc
            _ -> acc + lead.reliability
        )
        0.0
        relatedLeads

    denominator = supportSum + refuteSum
  in
    if denominator == 0.0 then
      0.5
    else
      supportSum / denominator
