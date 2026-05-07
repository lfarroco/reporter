module Main where

import Prelude

import CLI.Input (promptLine, readKey)
import CLI.Screen (renderScreen)
import CLI.Terminal
  ( ListCommand(..)
  , clampPage
  , pageCount
  , parseListCommand
  , renderListPromptHelp
  , renderNumberedListPage
  )
import Data.Array as Array
import Data.Int as Int
import Data.Maybe (Maybe(..), fromMaybe)
import Data.String (Pattern(..))
import Data.String as String
import Data.String.Common (toLower)
import Effect (Effect)
import Effect.Console (log)
import Game.API (GameState, LocationId(..), OptionAction(..), TimeOfDay(..), applyAction, currentOptions, describeLocation, selectOption)
import Game.Data (gameData, initialState)
import Game.Data.Locations (locationMaps)
import Game.Map as Map

-- | True when the tile map should be rendered and wasd/z are active.
-- | Suppressed while any overlay (dialogue, notebook, builder, etc.) is open.
isMapMode :: MapUIState -> GameState -> Boolean
isMapMode mapState state =
  mapState.mapId /= ""
    && not state.storyBuilderOpen
    && not state.notebookOpen
    && not state.locationPeopleOpen
    && not state.waitMenuOpen
    && not state.publishConfirmPending
    && state.activeDialogue == Nothing

pad2 :: Int -> String
pad2 value =
  if value < 10 then
    "0" <> show value
  else
    show value

-- ---------------------------------------------------------------------------
-- Map UI state – tracks the player's position on the tile map.
-- This is pure UI state; the game location (GameState.location) is managed
-- by Game.API independently.
-- ---------------------------------------------------------------------------

type MapUIState =
  { mapId   :: String
  , playerX :: Int
  , playerY :: Int
  }

initialMapState :: MapUIState
initialMapState = mapStateForLocation Nothing (LocationId "player-office")

-- | Derive the map to show based on the current game location.
-- | Locations without a dedicated map get an empty mapId.
mapStateForLocation :: Maybe LocationId -> LocationId -> MapUIState
mapStateForLocation fromLoc (LocationId "player-office") =
  case fromLoc of
    Just (LocationId "town-square") -> { mapId: "office", playerX: 10, playerY: 7 }
    _ -> { mapId: "office", playerX: 10, playerY: 4 }
mapStateForLocation fromLoc (LocationId "town-square") =
  case fromLoc of
    Just (LocationId "player-office") -> { mapId: "town-square", playerX: 1, playerY: 1 }
    Just (LocationId "mayor-office")  -> { mapId: "town-square", playerX: 10, playerY: 1 }
    Just (LocationId "park")          -> { mapId: "town-square", playerX: 8, playerY: 11 }
    Just (LocationId "diner")         -> { mapId: "town-square", playerX: 13, playerY: 11 }
    _ -> { mapId: "town-square", playerX: 2, playerY: 1 }
mapStateForLocation fromLoc (LocationId "mayor-office") =
  case fromLoc of
    Just (LocationId "town-square") -> { mapId: "mayor-office", playerX: 10, playerY: 8 }
    _ -> { mapId: "mayor-office", playerX: 10, playerY: 8 }
mapStateForLocation fromLoc (LocationId "diner") =
  case fromLoc of
    Just (LocationId "town-square") -> { mapId: "diner", playerX: 10, playerY: 1 }
    _ -> { mapId: "diner", playerX: 10, playerY: 1 }
mapStateForLocation fromLoc (LocationId "park") =
  case fromLoc of
    Just (LocationId "town-square") -> { mapId: "park", playerX: 10, playerY: 1 }
    Just (LocationId "forest")      -> { mapId: "park", playerX: 20, playerY: 6 }
    _ -> { mapId: "park", playerX: 10, playerY: 1 }
mapStateForLocation fromLoc (LocationId "forest") =
  case fromLoc of
    Just (LocationId "park") -> { mapId: "forest", playerX: 1, playerY: 6 }
    _ -> { mapId: "forest", playerX: 1, playerY: 6 }
mapStateForLocation _ _ = { mapId: "", playerX: 0, playerY: 0 }

-- | Find the tile map for the current UI state and game location.
findCurrentMap :: MapUIState -> GameState -> Maybe Map.TileMap
findCurrentMap mapState state =
  Array.find (\m -> m.id == mapState.mapId) (locationMaps state.location.id)

-- ---------------------------------------------------------------------------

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

-- ---------------------------------------------------------------------------
-- Dialogue modal
-- ---------------------------------------------------------------------------

-- Inner content width of the modal box.
modalInner :: Int
modalInner = 60

-- Pad a string with spaces on the right to reach width w.
padRight :: Int -> String -> String
padRight w s =
  let padding = w - String.length s
  in if padding <= 0 then s
     else s <> String.joinWith "" (Array.replicate padding " ")

-- Wrap text into lines no wider than maxWidth.
-- Pre-splits on \n so embedded newlines start a new box row.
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

renderDialogueModal :: Maybe String -> GameState -> Array String -> String
renderDialogueModal lastMessage state optionLabels =
  let
    barW   = modalInner + 2
    bar c  = String.joinWith "" (Array.replicate barW c)
    top    = "╔" <> bar "═" <> "╗"
    sep    = "╠" <> bar "═" <> "╣"
    bottom = "╚" <> bar "═" <> "╝"
    npcName = case state.activeDialogue of
      Just dId -> gameData.describeDialogue dId
      Nothing  -> ""
    speech = case lastMessage of
      Just m  ->
        -- Strip wide emoji prefixes (💬 from speechLine, 💡 from lead discovery).
        -- PureScript String.length counts code points, but emoji render as 2 terminal
        -- columns, so leaving them in shifts padRight by one column per emoji.
        let noSpeech = fromMaybe m (String.stripPrefix (Pattern "💬 ") m)
            noBulb   = String.joinWith "" (String.split (Pattern "💡 ") noSpeech)
        in  noBulb
      Nothing -> ""
    speechLines = if String.null speech then [ "" ] else wordWrap modalInner speech
    optLines = Array.mapWithIndex (\i l -> show (i + 1) <> ". " <> l) optionLabels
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

frameForState :: MapUIState -> GameState -> Int -> Maybe String -> String
frameForState mapState state page lastMessage =
  let
      optionLabels = map _.label (currentOptions gameData state)
      status =
        clockLabel state
          <> " | " <> timeOfDayLabel state
          <> " | " <> state.location.name
          <> " | credibility " <> formatOneDecimal state.credibility <> " " <> credibilityMeter state.credibility
          <> " | insight " <> show state.insight
          <> " | inbox " <> show (Array.length state.emailInbox)
      header =
        [ "Local Reporter"
        , "+----------------------------------------------------------------------+"
        , "| " <> status
        , "+----------------------------------------------------------------------+"
        ]
  in
    case state.activeDialogue of
      Just _ ->
        String.joinWith "\n" $
          header <>
          [ ""
          , renderDialogueModal lastMessage state optionLabels
          , ""
          , "Enter a number to respond."
          ]
      Nothing ->
        let
          totalPages   = pageCount optionLabels
          safePage     = clampPage page totalPages
          locationText = stripRedundantContext (describeLocation gameData state)
          messageSection =
            case lastMessage of
              Just message -> "Last event:\n" <> message <> "\n\n"
              Nothing -> ""
          mapMode = isMapMode mapState state
          mapSection =
            if mapMode then
              case findCurrentMap mapState state of
                Just tileMap ->
                  "wasd: move  z: interact  n: notebook  .: wait 30min\n"
                    <> Map.renderMap tileMap { x: mapState.playerX, y: mapState.playerY }
                    <> "\n"
                Nothing -> ""
            else ""
          helpText = renderListPromptHelp totalPages
          optionsSection =
            if mapMode then []
            else
              [ "Available options:"
              , renderNumberedListPage safePage optionLabels
              , ""
              , helpText
              , ""
              ]
        in
          String.joinWith "\n" $
            header <>
            [ ""
            , locationText
            , ""
            , mapSection
            ] <> optionsSection <>
            [ messageSection
            ]

runChoice :: Int -> MapUIState -> GameState -> Effect Unit
runChoice picked mapState state = do
  let result = selectOption gameData picked state
  let newMapState =
        if result.state.location.id /= state.location.id
    then mapStateForLocation (Just state.location.id) result.state.location.id
        else mapState   -- in-room action: keep the player's tile position
  runLoop newMapState result.state 0 (Just result.reply)

-- | Handle a tile-map movement step.
-- | Checks passability, fires exits (map transitions or game location moves).
handleMove :: MapUIState -> { dx :: Int, dy :: Int } -> GameState -> Int -> Effect Unit
handleMove mapState { dx, dy } state page =
  let
    newPos = { x: mapState.playerX + dx, y: mapState.playerY + dy }
  in
    case findCurrentMap mapState state of
      Nothing ->
        runLoop mapState state page Nothing
      Just tileMap ->
        if not (Map.isWalkable tileMap newPos) then
          -- Bump into wall – stay put, no message
          runLoop mapState state page Nothing
        else
          case Map.exitAt tileMap newPos of
            Just exit ->
              case exit.kind of
                Map.ToMap { mapId, enterX, enterY } ->
                  -- Cross into another tile map (still same game location)
                  runLoop { mapId, playerX: enterX, playerY: enterY } state page Nothing
                Map.ToLocation locId ->
                  -- Trigger a game-level move
                  let result = applyAction gameData Nothing (MoveToAction (LocationId locId)) state
                      newMapState =
                        if result.state.location.id /= state.location.id
                        then mapStateForLocation (Just state.location.id) result.state.location.id
                        else mapState   -- move blocked, stay put
                  in runLoop newMapState result.state 0 (Just result.reply)
            Nothing ->
              -- Normal step
              runLoop (mapState { playerX = newPos.x, playerY = newPos.y }) state page Nothing

-- | Handle the `z` interact key: fire the nearest adjacent tile interaction.
handleInteract :: MapUIState -> GameState -> Int -> Effect Unit
handleInteract mapState state page =
  case findCurrentMap mapState state of
    Nothing ->
      runLoop mapState state page (Just "Nothing to interact with.")
    Just tileMap ->
      case Map.adjacentInteraction tileMap state { x: mapState.playerX, y: mapState.playerY } of
        Nothing ->
          runLoop mapState state page (Just "Nothing nearby to interact with.")
        Just interaction ->
          let result = applyAction gameData (Just interaction.label) interaction.action state
              newMapState =
                if result.state.location.id /= state.location.id
                then mapStateForLocation (Just state.location.id) result.state.location.id
                else mapState
          in runLoop newMapState result.state 0 (Just result.reply)

handleInput :: String -> MapUIState -> GameState -> Int -> Maybe String -> Effect Unit
handleInput rawInput mapState state page _ =
  let
    input = toLower (String.trim rawInput)
    optionLabels = map _.label (currentOptions gameData state)
    optionCount = Array.length optionLabels
    totalPages = pageCount optionLabels
    safePage = clampPage page totalPages
  in
    case input of
      "w" -> handleMove mapState { dx:  0, dy: -1 } state page
      "s" -> handleMove mapState { dx:  0, dy:  1 } state page
      "a" -> handleMove mapState { dx: -1, dy:  0 } state page
      "d" -> handleMove mapState { dx:  1, dy:  0 } state page
      "z" -> handleInteract mapState state page
      "n" | isMapMode mapState state ->
        let result = applyAction gameData (Just "view notebook") ViewNotebookAction state
        in runLoop mapState result.state 0 (Just result.reply)
      "." | isMapMode mapState state ->
        let result = applyAction gameData (Just "wait 30 minutes") (WaitAction 30) state
        in runLoop mapState result.state 0 (Just result.reply)
      _ ->
        case parseListCommand rawInput of
          ListQuit ->
            log "Goodbye!"

          ListNextPage ->
            runLoop mapState state (clampPage (safePage + 1) totalPages) Nothing

          ListPrevPage ->
            runLoop mapState state (clampPage (safePage - 1) totalPages) Nothing

          ListPick picked ->
            if picked < 1 || picked > optionCount then do
              runLoop mapState state safePage (Just "Invalid option number for the current menu.")
            else
              runChoice picked mapState state

          ListInvalid ->
            runLoop mapState state safePage (Just "Please enter a valid command.")

runLoop :: MapUIState -> GameState -> Int -> Maybe String -> Effect Unit
runLoop mapState state page lastMessage = do
  renderScreen (frameForState mapState state page lastMessage)
  -- In map mode use raw single-keypress; menus use full-line input.
  input <-
    if isMapMode mapState state
    then readKey
    else promptLine "> "
  handleInput input mapState state page lastMessage

main :: Effect Unit
main = do
  runLoop initialMapState initialState 0 Nothing
