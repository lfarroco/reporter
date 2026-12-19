module Game.Data.Stories.Options where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
import Game.API (GameState, Lead, LeadId(..), LeadType(..), OptionAction(..), PlayerOption, Support(..), leadGate)

baseLead :: Lead
baseLead =
  { id: LeadId ""
  , description: ""
  , leadType: InterviewLead
  , restricted: false
  , source: ""
  , sourceDialogueId: Nothing
  , dimensions: []
  , supportsOrContradicts: Supports
  , reactions: []
  }

option :: String -> OptionAction -> PlayerOption
option label action = { label, action }

repeatableIpQuestion :: String -> Int -> String -> PlayerOption
repeatableIpQuestion baseLabel cost line =
  option (baseLabel <> " (✨" <> show cost <> " IP)") (SpendIPAndSpeakAction cost line)

repeatableIpLeadQuestion :: String -> Int -> String -> LeadId -> PlayerOption
repeatableIpLeadQuestion baseLabel cost line leadId =
  option (baseLabel <> " (✨" <> show cost <> " IP)") (SpendIPAndDiscoverLeadAction cost line leadId)

optionsWhen :: Boolean -> Array PlayerOption -> Array PlayerOption
optionsWhen condition options =
  if condition then options else []

anyLeadKnown :: Array LeadId -> GameState -> Boolean
anyLeadKnown leadIds state = Array.any (\leadId -> leadGate leadId state) leadIds

optionsWhenAnyLead :: Array LeadId -> GameState -> Array PlayerOption -> Array PlayerOption
optionsWhenAnyLead leadIds state = optionsWhen (anyLeadKnown leadIds state)

eitherOption :: Boolean -> PlayerOption -> PlayerOption -> PlayerOption
eitherOption condition onTrue onFalse =
  if condition then onTrue else onFalse

backAndLeave :: String -> Array PlayerOption
backAndLeave backLine =
  [ option "back to broader questions" (ClearDialogueNodeAction backLine)
  , option "leave conversation" EndDialogueAction
  ]
