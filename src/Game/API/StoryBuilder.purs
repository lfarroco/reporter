module Game.API.StoryBuilder where

import Prelude

import Data.Array as Array
import Data.Foldable (elem, intercalate)
import Data.Maybe (Maybe(..))
import Game.API.Table (renderTable, Column)
import Game.API.Clock (describeTimeOfDay)
import Game.API.Scoring (completenessScore)
import Game.API.Types (GameData, GameState, Lead, LeadId, OptionAction(..), PlayerOption, StoryDimension(..))

renderStoryDimension :: StoryDimension -> String
renderStoryDimension dimension =
  case dimension of
    WhoDimension -> "who"
    WhatDimension -> "what"
    WhenDimension -> "when"
    WhereDimension -> "where"
    HowDimension -> "how"

renderDimensions :: Array StoryDimension -> String
renderDimensions dimensions =
  if Array.null dimensions then "-"
  else intercalate ", " (map renderStoryDimension dimensions)

leadColumns :: Array (Column Lead)
leadColumns =
  [ { header: "description", render: _.description, maxWidth: Just 52 }
  , { header: "source",      render: _.source, maxWidth: Nothing }
  , { header: "covers",      render: \lead -> renderDimensions lead.dimensions, maxWidth: Just 24 }
  ]

renderLeadTable :: Array Lead -> String
renderLeadTable = renderTable leadColumns

hasCoveredDimension :: StoryDimension -> Array Lead -> Boolean
hasCoveredDimension dimension leads =
  Array.any (\lead -> elem dimension lead.dimensions) leads

dimensionChecklistLine :: Array Lead -> String
dimensionChecklistLine leads =
  let
    dimensions = [ WhoDimension, WhatDimension, WhenDimension, WhereDimension, HowDimension ]
  in
    "5 W/H: "
      <> intercalate " "
          (map
            (\dimension ->
              "[" <> (if hasCoveredDimension dimension leads then "x" else " ") <> "] " <> renderStoryDimension dimension
            )
            dimensions
          )

storyLeadIdsByName :: GameData -> String -> Array LeadId
storyLeadIdsByName gameData storyName =
  case Array.find (\story -> story.name == storyName) gameData.stories of
    Just story -> story.leadIds
    Nothing -> []

activeStoryLeadIds :: GameData -> GameState -> String -> Array LeadId
activeStoryLeadIds gameData state storyName =
  case Array.find (\story -> story.name == storyName) gameData.stories of
    Nothing -> []
    Just story ->
      if Array.null story.outcomes then
        story.leadIds
      else
        case Array.find (\entry -> entry.storyName == storyName) state.activeStoryOutcomes of
          Nothing -> story.leadIds
          Just { outcomeId } ->
            let
              inactiveLeadIds =
                Array.concatMap
                  (\outcome -> if outcome.id == outcomeId then [] else map _.id outcome.specificLeads)
                  story.outcomes
            in
              Array.filter (\leadId -> not (elem leadId inactiveLeadIds)) story.leadIds

selectedLeadsForActiveStory :: GameData -> GameState -> Array Lead
selectedLeadsForActiveStory gameData state =
  case state.activeStoryId of
    Just storyName ->
      let
        storyLeadIds = activeStoryLeadIds gameData state storyName
        filteredIds = Array.filter (\leadId -> elem leadId storyLeadIds) state.selectedStoryLeads
      in
        Array.mapMaybe gameData.findLead filteredIds

    Nothing ->
      []

selectionProgressLine :: GameData -> GameState -> String
selectionProgressLine gameData state =
  case state.activeStoryId of
    Just storyName ->
      let
        storyLeadIds = activeStoryLeadIds gameData state storyName
        discoveredCount = Array.length (Array.filter (\leadId -> elem leadId state.discoveredLeads) storyLeadIds)
        selectedCount = Array.length (Array.filter (\leadId -> elem leadId state.selectedStoryLeads) storyLeadIds)
      in
        "Selected leads: " <> show selectedCount <> "/" <> show discoveredCount <> " discovered"

    Nothing ->
      "Selected leads: 0"

draftPreviewLine :: GameData -> GameState -> String
draftPreviewLine gameData state =
  let
    leads = selectedLeadsForActiveStory gameData state
  in
    if Array.null leads then
      "Draft preview: choose at least one lead."
    else
      "Draft preview - completeness: " <> show (completenessScore leads)

selectionFeedbackReply :: GameData -> String -> GameState -> String
selectionFeedbackReply gameData base state =
  base <> "\n" <> selectionProgressLine gameData state <> "\n" <> draftPreviewLine gameData state

renderStoryBuilderScreen :: GameData -> GameState -> String
renderStoryBuilderScreen gameData state =
  let
    baseHeader =
      "Time: " <> describeTimeOfDay state.timeOfDay <> "\n"
        <> "Location: " <> state.location.name <> "\n"
  in
    case state.activeStoryId of
      Nothing ->
        baseHeader
          <> "Story Desk\n"
          <> "Choose a story to work on."

      Just storyName ->
        let
          leads = selectedLeadsForActiveStory gameData state
          storyLeadIds = activeStoryLeadIds gameData state storyName
          discoveredLeads =
            Array.mapMaybe gameData.findLead
              (Array.filter (\lid -> elem lid state.discoveredLeads) storyLeadIds)
          tableLines =
            if Array.null discoveredLeads then []
            else [ renderLeadTable discoveredLeads ]
          summaryLines =
            [ "Story Draft: " <> storyName
            , selectionProgressLine gameData state
            , draftPreviewLine gameData state
            , dimensionChecklistLine leads
            ]
        in
          baseHeader <> intercalate "\n" (summaryLines <> tableLines)

storyBuilderOptions :: GameData -> GameState -> Array PlayerOption
storyBuilderOptions gameData state =
  case state.activeStoryId of
    Nothing ->
      map
        (\story ->
          let
            suffix = if elem story.name state.resolvedStories then " [resolved]" else ""
          in
            { label: story.name <> suffix, action: OpenStoryForEditingAction story.name }
        )
        gameData.stories
        <> [ { label: "close notebook", action: CloseStoryBuilderAction } ]
    Just storyName ->
      let
        storyLeadIds = activeStoryLeadIds gameData state storyName
        discoveredLeadOptions =
          Array.mapMaybe
            (\leadId -> do
              lead <- gameData.findLead leadId
              if not (elem leadId state.discoveredLeads) then Nothing
              else if elem leadId state.selectedStoryLeads then
                Just { label: "[x] - " <> lead.description, action: DeselectStoryLeadAction leadId }
              else
                Just { label: "[ ] - " <> lead.description, action: SelectStoryLeadAction leadId }
            )
            storyLeadIds

        lockedLeadSlots =
          Array.mapMaybe
            (\entry ->
              if entry.discovered then
                Nothing
              else
                Just { label: "[ ] - undiscovered lead #" <> show entry.index, action: SelectStoryLeadAction entry.leadId }
            )
            (Array.mapWithIndex
              (\idx leadId ->
                { index: idx + 1
                , leadId
                , discovered: elem leadId state.discoveredLeads
                }
              )
              storyLeadIds
            )

        publishOptions =
          if state.publishConfirmPending then
            [ { label: "publish anyway", action: ConfirmPublishStoryAction }
            , { label: "keep editing", action: CancelPublishStoryAction }
            ]
          else
            [ { label: "publish story", action: PublishStoryAction } ]
      in
        discoveredLeadOptions
          <> publishOptions
          <> [ { label: "back to stories", action: BackToStoryListAction } ]
          <> lockedLeadSlots
