module Web.Bridge
  ( WebDimension
  , WebLeadRow
  , WebOption
  , WebResult
  , WebView
  , choose
  , start
  ) where

import Prelude

import Data.Array as Array
import Data.Foldable (elem)
import Data.Maybe (Maybe(..))
import Data.String (Pattern(..))
import Data.String as String
import Game.API
  ( GameState
  , OptionAction(..)
  , StoryDimension(..)
  , TimeOfDay(..)
  , activeStoryLeadIds
  , clockLabel
  , currentOptions
  , describeLocation
  , draftPreviewLine
  , hasCoveredDimension
  , renderDimensions
  , renderStoryDimension
  , selectOption
  , selectedLeadsForActiveStory
  , selectionProgressLine
  )
import Game.Data (gameData, initialStateWithSeed)

type WebDimension =
  { name :: String
  , covered :: Boolean
  }

type WebLeadRow =
  { description :: String
  , source :: String
  , covers :: String
  , selected :: Boolean
  , optionIndex :: Int
  }

type WebOption =
  { index :: Int
  , label :: String
  }

type WebView =
  { clock :: String
  , timeOfDay :: String
  , locationName :: String
  , credibility :: Number
  , insight :: Int
  , maxInsight :: Int
  , resolvedCount :: Int
  , totalStories :: Int
  , mode :: String
  , speakerName :: String
  , body :: String
  , storyDraftName :: String
  , storyProgress :: String
  , storyPreview :: String
  , undiscoveredLeadCount :: Int
  , storyDimensions :: Array WebDimension
  , storyLeads :: Array WebLeadRow
  , lastReply :: String
  , options :: Array WebOption
  , victory :: Boolean
  , gameOver :: Boolean
  }

type WebResult =
  { state :: GameState
  , view :: WebView
  }

stripContextHeader :: String -> String
stripContextHeader text =
  case Array.uncons (String.split (Pattern "\n") text) of
    Just { head: first, tail: remaining } ->
      case Array.uncons remaining of
        Just { head: second, tail: rest }
          | String.contains (Pattern "Time:") first && String.contains (Pattern "Location:") second ->
              String.joinWith "\n" rest
        _ -> text
    Nothing -> text

timeLabel :: TimeOfDay -> String
timeLabel Day = "Day"
timeLabel Night = "Night"

modeForState :: GameState -> String
modeForState state
  | state.victoryAchieved = "victory"
  | state.gameOver = "gameover"
  | otherwise =
      case state.activeDialogue of
        Just _ -> "dialogue"
        Nothing ->
          if state.storyBuilderOpen then
            "story-builder"
          else if state.notebookOpen then
            "notebook"
          else
            "explore"

storyDraftLeadsForWeb :: GameState -> Array WebLeadRow
storyDraftLeadsForWeb state =
  case state.activeStoryId of
    Nothing -> []
    Just storyName ->
      let
        leadIds = activeStoryLeadIds gameData state storyName
        discovered =
          Array.mapMaybe
            (\leadId -> do
              lead <- gameData.findLead leadId
              if elem leadId state.discoveredLeads then
                Just lead
              else
                Nothing
            )
            leadIds
      in
        Array.mapWithIndex
          (\idx lead ->
            { description: lead.description
            , source: lead.source
            , covers: renderDimensions lead.dimensions
            , selected: elem lead.id state.selectedStoryLeads
            , optionIndex: idx + 1
            }
          )
          discovered

undiscoveredCountForWeb :: GameState -> Int
undiscoveredCountForWeb state =
  case state.activeStoryId of
    Nothing -> 0
    Just storyName ->
      let
        leadIds = activeStoryLeadIds gameData state storyName
      in
        Array.length (Array.filter (\leadId -> not (elem leadId state.discoveredLeads)) leadIds)

storyDimensionsForWeb :: GameState -> Array WebDimension
storyDimensionsForWeb state =
  let
    selected = selectedLeadsForActiveStory gameData state
    dimensions = [ WhoDimension, WhatDimension, WhenDimension, WhereDimension, HowDimension ]
  in
    map
      (\dimension ->
        { name: renderStoryDimension dimension
        , covered: hasCoveredDimension dimension selected
        }
      )
      dimensions

formatOptionLabel :: GameState -> OptionAction -> String -> String
formatOptionLabel state action label =
  case action of
    CloseStoryBuilderAction -> "leave typewriter"
    _ ->
      if state.storyBuilderOpen && label == "close notebook" then
        "leave typewriter"
      else
        label

toView :: GameState -> String -> WebView
toView state lastReply =
  let
    rawOptions = currentOptions gameData state
    indexedOptions =
      Array.mapWithIndex
        (\idx opt -> { index: idx + 1, label: formatOptionLabel state opt.action opt.label })
        rawOptions
    options =
      Array.filter (\opt -> not (String.contains (Pattern "undiscovered lead #") opt.label)) indexedOptions
    speakerName =
      case state.activeDialogue of
        Just dialogueId -> gameData.describeDialogue dialogueId
        Nothing -> ""
    storyDraftName =
      case state.activeStoryId of
        Just name -> name
        Nothing -> ""
    body =
      if state.storyBuilderOpen then
        case state.activeStoryId of
          Nothing -> "Choose a story from your desk to compose and file."
          Just _ -> ""
      else
        stripContextHeader (describeLocation gameData state)
    cleanReply =
      if state.storyBuilderOpen && lastReply == "Notebook opened. Select a story to work on." then
        "You sit down at the typewriter. Select a story to draft."
      else
        lastReply
  in
    { clock: clockLabel state
    , timeOfDay: timeLabel state.timeOfDay
    , locationName: state.location.name
    , credibility: state.credibility
    , insight: state.insight
    , maxInsight: state.maxInsight
    , resolvedCount: Array.length state.resolvedStories
    , totalStories: Array.length gameData.stories
    , mode: modeForState state
    , speakerName
    , body
    , storyDraftName
    , storyProgress: selectionProgressLine gameData state
    , storyPreview: draftPreviewLine gameData state
    , undiscoveredLeadCount: undiscoveredCountForWeb state
    , storyDimensions: storyDimensionsForWeb state
    , storyLeads: storyDraftLeadsForWeb state
    , lastReply: cleanReply
    , options
    , victory: state.victoryAchieved
    , gameOver: state.gameOver
    }

start :: Int -> WebResult
start seed =
  let
    initial = initialStateWithSeed seed
  in
    { state: initial
    , view: toView initial ""
    }

choose :: GameState -> Int -> WebResult
choose state picked =
  let
    result = selectOption gameData picked state
  in
    { state: result.state
    , view: toView result.state result.reply
    }
