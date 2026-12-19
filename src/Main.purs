module Main where

import Prelude

import CLI.Input (randomSeed, readKey)
import CLI.Screen (renderScreen)
import CLI.Terminal
  ( ListCommand(..)
  , clampPage
  , pageCount
  , pageSize
  , parseListCommand
  , renderCursorListPage
  , renderListPromptHelp
  )
import Data.Array as Array
import Data.Int as Int
import Data.Maybe (Maybe(..), fromMaybe)
import Data.String (Pattern(..))
import Data.String as String
import Data.String.Common (toLower)
import Effect (Effect)
import Effect.Console (log)
import Game.API (GameState, TimeOfDay(..), currentOptions, describeLocation, selectOption)
import Game.Data (gameData, initialStateWithSeed)

pad2 :: Int -> String
pad2 value =
  if value < 10 then
    "0" <> show value
  else
    show value

clockLabel :: GameState -> String
clockLabel state = pad2 state.currentHour <> ":" <> pad2 state.currentMinute

timeOfDayLabel :: GameState -> String
timeOfDayLabel state =
  case state.timeOfDay of
    Day -> "Day"
    Night -> "Night"

formatOneDecimal :: Number -> String
formatOneDecimal value =
  show (Int.toNumber (Int.round (value * 10.0)) / 10.0)

clampZeroToTen :: Int -> Int
clampZeroToTen value =
  if value < 0 then
    0
  else if value > 10 then
    10
  else
    value

credibilityMeter :: Number -> String
credibilityMeter credibility =
  let
    filled = clampZeroToTen (Int.round (credibility * 10.0))
    empty = 10 - filled
  in
    "[" <> String.joinWith "" (Array.replicate filled "#") <> String.joinWith "" (Array.replicate empty "-") <> "]"

stripRedundantContext :: String -> String
stripRedundantContext text =
  case Array.uncons (String.split (Pattern "\n") text) of
    Just { head: first, tail: remaining } ->
      case Array.uncons remaining of
        Just { head: second, tail: rest }
          | String.contains (Pattern "Time:") first && String.contains (Pattern "Location:") second ->
              String.joinWith "\n" rest
        _ -> text
    Nothing -> text

modalInner :: Int
modalInner = 64

extraWideCount :: String -> Int
extraWideCount s =
  Array.length (String.split (Pattern "✨") s) - 1

padRight :: Int -> String -> String
padRight w s =
  let padding = w - (String.length s + extraWideCount s)
  in if padding <= 0 then s
     else s <> String.joinWith "" (Array.replicate padding " ")

wordWrap :: Int -> String -> Array String
wordWrap maxWidth text =
  Array.concatMap wrapParagraph (String.split (Pattern "\n") text)
  where
  wrapParagraph para
    | String.null para = [ "" ]
    | otherwise = Array.foldl foldWord [] (String.split (Pattern " ") para)
  foldWord acc word =
    case Array.last acc of
      Nothing -> [ word ]
      Just lastLine ->
        let candidate = if String.null lastLine then word else lastLine <> " " <> word
        in  if String.length candidate <= maxWidth
              then case Array.init acc of
                Nothing   -> [ candidate ]
                Just rest -> rest <> [ candidate ]
              else acc <> [ word ]

boxRow :: String -> String
boxRow s = "║ " <> padRight modalInner s <> " ║"

stripEmojiPrefixes :: String -> String
stripEmojiPrefixes text =
  let
    noSpeech = String.joinWith "" (String.split (Pattern "💬 ") text)
    noBulb = String.joinWith "" (String.split (Pattern "💡 ") noSpeech)
  in
    noBulb

renderDialogueModal :: Maybe String -> GameState -> Array String -> Int -> String
renderDialogueModal lastMessage state optionLabels selectedOption =
  let
    barW   = modalInner + 2
    bar c  = String.joinWith "" (Array.replicate barW c)
    top    = "╔" <> bar "═" <> "╗"
    sep    = "╠" <> bar "═" <> "╣"
    bottom = "╚" <> bar "═" <> "╝"
    npcName = case state.activeDialogue of
      Just dId -> gameData.describeDialogue dId
      Nothing  -> ""
    speech = fromMaybe "" (map stripEmojiPrefixes lastMessage)
    speechLines = if String.null speech then [ "" ] else wordWrap modalInner speech
    optLines =
      Array.mapWithIndex
        (\i l ->
          let
            index = i + 1
            marker = if index == selectedOption then ">" else " "
          in
            marker <> " " <> show index <> ". " <> l
        )
        optionLabels
  in
    String.joinWith "\n" $
      [ top
      , boxRow npcName
      , sep
      , boxRow ""
      ] <>
      map boxRow speechLines <>
      [ boxRow ""
      , sep
      ] <>
      map boxRow optLines <>
      [ bottom
      ]

renderEndingModal :: GameState -> Maybe String -> String
renderEndingModal state lastMessage =
  let
    barW = modalInner + 2
    bar c = String.joinWith "" (Array.replicate barW c)
    top = "╔" <> bar "═" <> "╗"
    sep = "╠" <> bar "═" <> "╣"
    bottom = "╚" <> bar "═" <> "╝"
    title =
      if state.victoryAchieved then
        "EDITION COMPLETE — VICTORY"
      else
        "FIRED — GAME OVER"
    body = fromMaybe "" (map stripEmojiPrefixes lastMessage)
    bodyLines = if String.null body then [ "" ] else wordWrap modalInner body
  in
    String.joinWith "\n" $
      [ top
      , boxRow title
      , sep
      , boxRow ""
      ] <>
      map boxRow bodyLines <>
      [ boxRow ""
      , bottom
      ]

clampCursor :: Int -> Int -> Int
clampCursor optionCount cursor
  | optionCount <= 0 = 0
  | cursor <= 0 = 1
  | cursor > optionCount = optionCount
  | otherwise = cursor

cursorPage :: Int -> Int -> Int
cursorPage optionCount cursor =
  let
    bounded = clampCursor optionCount cursor
  in
    if bounded <= 0 then 0 else (bounded - 1) / pageSize

moveCursorUp :: Int -> Int -> Int
moveCursorUp optionCount cursor
  | optionCount <= 0 = 0
  | cursor <= 1 = optionCount
  | otherwise = cursor - 1

moveCursorDown :: Int -> Int -> Int
moveCursorDown optionCount cursor
  | optionCount <= 0 = 0
  | cursor >= optionCount = 1
  | otherwise = cursor + 1

frameForState :: GameState -> Int -> Int -> Maybe String -> String
frameForState state _ cursor lastMessage =
  let
    optionLabels = map _.label (currentOptions gameData state)
    optionCount = Array.length optionLabels
    safeCursor = clampCursor optionCount cursor
    totalStories = Array.length gameData.stories
    resolvedCount = Array.length state.resolvedStories
    status =
      clockLabel state
        <> " | " <> timeOfDayLabel state
        <> " | " <> state.location.name
        <> " | credibility " <> formatOneDecimal state.credibility <> " " <> credibilityMeter state.credibility
        <> " | insight " <> show state.insight <> "/" <> show state.maxInsight
        <> " | stories " <> show resolvedCount <> "/" <> show totalStories
    headerInnerWidth = 94
    headerBorder fill left right = left <> String.joinWith "" (Array.replicate headerInnerWidth fill) <> right
    statusContent = " " <> status
    statusPad = max 0 (headerInnerWidth - String.length statusContent)
    statusLine = "║" <> statusContent <> String.joinWith "" (Array.replicate statusPad " ") <> "║"
    header =
      [ "Local Reporter"
      , headerBorder "═" "╔" "╗"
      , statusLine
      , headerBorder "═" "╚" "╝"
      ]
  in
    if state.victoryAchieved || state.gameOver then
      String.joinWith "\n" $
        header <>
        [ ""
        , renderEndingModal state lastMessage
        , ""
        , "Press any key to exit."
        ]
    else
      case state.activeDialogue of
        Just _ ->
          String.joinWith "\n" $
            header <>
            [ ""
            , renderDialogueModal lastMessage state optionLabels safeCursor
            , ""
            , "w/s or up/down: move  enter: respond  0/q: quit"
            ]
        Nothing ->
          let
            totalPages = pageCount optionLabels
            safePage = cursorPage optionCount safeCursor
            locationText = stripRedundantContext (describeLocation gameData state)
            messageSection =
              case lastMessage of
                Just message -> [ "Last event:", message, "" ]
                Nothing -> []
            helpText = renderListPromptHelp totalPages
          in
            String.joinWith "\n" $
              header <>
              [ ""
              , locationText
              , ""
              ] <>
              messageSection <>
              [ "Available options:"
              , renderCursorListPage safePage safeCursor optionLabels
              , ""
              , helpText
              ]

runChoice :: Int -> GameState -> Effect Unit
runChoice picked state = do
  let result = selectOption gameData picked state
  runLoop result.state 0 1 (Just result.reply)

handleInput :: String -> GameState -> Int -> Int -> Maybe String -> Effect Unit
handleInput rawInput state page cursor lastMessage =
  if state.victoryAchieved || state.gameOver then
    log "\nThanks for playing Local Reporter!"
  else
    let
      input = toLower (String.trim rawInput)
      optionLabels = map _.label (currentOptions gameData state)
      optionCount = Array.length optionLabels
      totalPages = pageCount optionLabels
      safePage = clampPage page totalPages
      safeCursor = clampCursor optionCount cursor
    in
      case input of
        "w" ->
          let nextCursor = moveCursorUp optionCount safeCursor
          in runLoop state (cursorPage optionCount nextCursor) nextCursor lastMessage
        "up" ->
          let nextCursor = moveCursorUp optionCount safeCursor
          in runLoop state (cursorPage optionCount nextCursor) nextCursor lastMessage
        "s" ->
          let nextCursor = moveCursorDown optionCount safeCursor
          in runLoop state (cursorPage optionCount nextCursor) nextCursor lastMessage
        "down" ->
          let nextCursor = moveCursorDown optionCount safeCursor
          in runLoop state (cursorPage optionCount nextCursor) nextCursor lastMessage
        "enter" ->
          if optionCount <= 0 then
            runLoop state safePage safeCursor (Just "No options available.")
          else
            runChoice safeCursor state
        _ ->
          case parseListCommand rawInput of
            ListQuit ->
              log "\nGoodbye!"

            ListNextPage ->
              let
                nextPage = clampPage (safePage + 1) totalPages
                nextCursor = clampCursor optionCount (nextPage * pageSize + 1)
              in
                runLoop state nextPage nextCursor lastMessage

            ListPrevPage ->
              let
                prevPage = clampPage (safePage - 1) totalPages
                nextCursor = clampCursor optionCount (prevPage * pageSize + 1)
              in
                runLoop state prevPage nextCursor lastMessage

            ListPick picked ->
              if picked < 1 || picked > optionCount then
                runLoop state safePage safeCursor (Just "Invalid option number for the current menu.")
              else
                runChoice picked state

            ListInvalid ->
              runLoop state safePage safeCursor (Just "Please enter a valid command.")

runLoop :: GameState -> Int -> Int -> Maybe String -> Effect Unit
runLoop state page cursor lastMessage = do
  renderScreen (frameForState state page cursor lastMessage)
  input <- readKey
  handleInput input state page cursor lastMessage

main :: Effect Unit
main = do
  seed <- randomSeed
  runLoop (initialStateWithSeed seed) 0 1 Nothing
