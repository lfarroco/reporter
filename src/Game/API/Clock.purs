module Game.API.Clock where

import Prelude

import Data.Int as Int
import Game.API.Types (GameState, StepResult, TimeOfDay(..))

dayStartHour :: Int
dayStartHour = 8

dayStartMinute :: Int
dayStartMinute = 0

dayEndHour :: Int
dayEndHour = 22

dayEndMinute :: Int
dayEndMinute = 0

minutesPerDay :: Int
minutesPerDay = 24 * 60

describeTimeOfDay :: TimeOfDay -> String
describeTimeOfDay timeOfDay =
  case timeOfDay of
    Day -> "Day"
    Night -> "Night"

timeOfDayFromHour :: Int -> TimeOfDay
timeOfDayFromHour hour
  | hour >= dayStartHour && hour < dayEndHour = Day
  | otherwise = Night

normalizeClockMinutes :: Int -> Int
normalizeClockMinutes minutes =
  ((minutes `mod` minutesPerDay) + minutesPerDay) `mod` minutesPerDay

advanceTime :: Int -> GameState -> GameState
advanceTime minutes state =
  let
    currentTotal = (state.currentHour * 60) + state.currentMinute
    nextTotal = normalizeClockMinutes (currentTotal + minutes)
    nextHour = Int.quot nextTotal 60
    nextMinute = nextTotal `mod` 60
  in
    state
      { currentHour = nextHour
      , currentMinute = nextMinute
      , timeOfDay = timeOfDayFromHour nextHour
      }

pad2 :: Int -> String
pad2 value =
  if value < 10 then
    "0" <> show value
  else
    show value

clockLabel :: GameState -> String
clockLabel state = pad2 state.currentHour <> ":" <> pad2 state.currentMinute

addTimeCost :: Int -> StepResult -> StepResult
addTimeCost minutes result =
  result { state = advanceTime minutes result.state }
