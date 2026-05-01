module Game.API.StoryBuilder where

import Prelude

import Data.Array as Array
import Data.Foldable (elem, intercalate)
import Data.Maybe (Maybe(..))
import Data.String as String
import Game.API.Clock (describeTimeOfDay)
import Game.API.Scoring (completenessScore, coherenceScore, truthScore)
import Game.API.Types (GameData, GameState, Lead, LeadId, OptionAction(..), PlayerOption, Reaction, Sentiment(..), StoryDimension(..))

renderStoryDimension :: StoryDimension -> String
renderStoryDimension dimension =
  case dimension of
    WhoDimension -> "who"
    WhatDimension -> "what"
    WhenDimension -> "when"
    WhereDimension -> "where"
    HowDimension -> "how"

renderReaction :: Reaction -> String
renderReaction r =
  r.name <> case r.sentiment of
    Likes -> "+"
    Dislikes -> "-"

renderReactions :: Array Reaction -> String
renderReactions reactions =
  if Array.null reactions then "-"
  else intercalate ", " (map renderReaction reactions)

padRight :: Int -> String -> String
padRight n s =
  let padding = n - String.length s
  in if padding <= 0 then s else s <> String.fromCodePointArray (Array.replicate padding (String.codePointFromChar ' '))

leadTableRow :: Lead -> String
leadTableRow lead =
  "| " <> padRight 30 lead.description
    <> " | " <> padRight 12 lead.source
    <> " | " <> padRight 5 (show lead.reliability)
    <> " | " <> renderReactions lead.reactions
    <> " |"

leadTableHeader :: String
leadTableHeader =
  "| " <> padRight 30 "description"
    <> " | " <> padRight 12 "source"
    <> " | " <> padRight 5 "rel"
    <> " | reactions |"
    <> "\n"
    <> "| " <> String.fromCodePointArray (Array.replicate 32 (String.codePointFromChar '-'))
    <> "| " <> String.fromCodePointArray (Array.replicate 14 (String.codePointFromChar '-'))
    <> "| " <> String.fromCodePointArray (Array.replicate 7 (String.codePointFromChar '-'))
    <> "| ----------- |"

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

selectedLeadsForActiveStory :: GameData -> GameState -> Array Lead
selectedLeadsForActiveStory gameData state =
  case state.activeStoryId of
    Just storyName ->
      let
        storyLeadIds = storyLeadIdsByName gameData storyName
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
        storyLeadIds = storyLeadIdsByName gameData storyName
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
      "Draft preview - truth: " <> show (truthScore leads)
        <> " | coherence: " <> show (coherenceScore leads)
        <> " | completeness: " <> show (completenessScore leads)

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
          storyLeadIds = storyLeadIdsByName gameData storyName
          discoveredLeads =
            Array.mapMaybe gameData.findLead
              (Array.filter (\lid -> elem lid state.discoveredLeads) storyLeadIds)
          tableLines =
            if Array.null discoveredLeads then []
            else [ leadTableHeader ] <> map leadTableRow discoveredLeads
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
      map (\story -> { label: story.name, action: OpenStoryForEditingAction story.name }) gameData.stories
        <> [ { label: "close notebook", action: CloseStoryBuilderAction } ]
    Just storyName ->
      let
        storyLeadIds = storyLeadIdsByName gameData storyName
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
