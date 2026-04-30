module Game.API.Notebook where

import Prelude

import Data.Array as Array
import Data.Foldable (elem, intercalate)
import Data.Maybe (Maybe(..))
import Game.API.Trust (formatSignedReputationDelta, reputationPercent)
import Game.API.Types (DialogueId, GameData, GameState, LeadId, LeadType(..), NotebookSection(..), OptionAction(..), PlayerOption, StoryInfo)

describeLeadType :: LeadType -> String
describeLeadType leadType =
  case leadType of
    InterviewLead -> "interview"
    ObservationLead -> "observation"
    PhotoLead -> "photo"
    DocumentLead -> "document"

renderNotebookPerson :: GameData -> GameState -> DialogueId -> String
renderNotebookPerson gameData state dialogueId =
  let
    eventLines =
      map
        (\event ->
          "- " <> formatSignedReputationDelta event.delta <> " " <> event.reason
        )
        (Array.filter (\event -> event.dialogueId == dialogueId) state.reputationEvents)
  in
    gameData.describeDialogue dialogueId <> "\n"
      <> gameData.notebookEntryForDialogue dialogueId <> "\n"
      <> "reputation: " <> show (reputationPercent dialogueId state) <> "/100\n"
      <> "events:\n"
      <> if Array.null eventLines then "- none yet" else intercalate "\n" eventLines

notebookPeopleOptions :: GameData -> GameState -> Array PlayerOption
notebookPeopleOptions gameData state =
  let
    personOptions =
      map
        (\dialogueId ->
          { label: gameData.describeDialogue dialogueId <> " (" <> show (reputationPercent dialogueId state) <> "/100)"
          , action: OpenNotebookPersonAction dialogueId
          }
        )
        state.metDialogues
  in
    personOptions
      <> [ { label: "back", action: BackToNotebookSectionsAction }
         , { label: "close notebook", action: CloseNotebookAction }
         ]

renderPeopleNotebook :: GameData -> GameState -> String
renderPeopleNotebook gameData state =
  if Array.null state.metDialogues then
    "none"
  else
    intercalate "\n"
      (map
        (\dialogueId ->
          gameData.describeDialogue dialogueId <> " (" <> show (reputationPercent dialogueId state) <> "/100)"
            <> " - " <> gameData.notebookEntryForDialogue dialogueId
        )
        state.metDialogues
      )

renderEvidenceNotebook :: GameData -> GameState -> String
renderEvidenceNotebook gameData { discoveredLeads } =
  if Array.null discoveredLeads then
    "none"
  else
    intercalate "\n"
      (Array.mapMaybe
        (\leadId -> do
          lead <- gameData.findLead leadId
          pure (describeLeadType lead.leadType <> ": " <> lead.description)
        )
        discoveredLeads
      )

discoveredStorySummaries :: GameData -> GameState -> Array { name :: String, summary :: String }
discoveredStorySummaries gameData { discoveredLeads } =
  Array.mapMaybe
    (\story ->
      let
        discoveredStoryLeadIds =
          Array.filter (\leadId -> elem leadId discoveredLeads) story.leadIds
      in
        if Array.null discoveredStoryLeadIds then
          Nothing
        else
          Just
            { name: story.name
            , summary:
                story.name
                  <> "\n"
                  <> intercalate "\n"
                      (Array.mapMaybe
                        (\leadId -> do
                          lead <- gameData.findLead leadId
                          pure ("- " <> lead.description)
                        )
                        discoveredStoryLeadIds
                      )
            }
    )
    gameData.stories

renderStoriesNotebook :: GameData -> GameState -> String
renderStoriesNotebook gameData state =
  let
    discoveredStories = discoveredStorySummaries gameData state
  in
    if Array.null discoveredStories then
      "none"
    else
      intercalate "\n" (map _.summary discoveredStories)

renderNotebookStory :: GameData -> GameState -> String -> String
renderNotebookStory gameData { discoveredLeads } storyName =
  case Array.find (\story -> story.name == storyName) gameData.stories of
    Nothing ->
      "Story not found."
    Just story ->
      let
        discoveredStoryLeads =
          Array.mapMaybe
            (\leadId -> do
              if elem leadId discoveredLeads then gameData.findLead leadId else Nothing
            )
            story.leadIds
      in
        if Array.null discoveredStoryLeads then
          "No discovered leads yet for this story."
        else
          story.name <> "\n" <> intercalate "\n" (map (\lead -> "- " <> lead.description) discoveredStoryLeads)

notebookStoryOptions :: GameData -> GameState -> Array PlayerOption
notebookStoryOptions gameData state =
  let
    storyOptions =
      map
        (\story -> { label: story.name, action: OpenNotebookStoryAction story.name })
        (discoveredStorySummaries gameData state)
  in
    storyOptions
      <> [ { label: "back", action: BackToNotebookSectionsAction }
         , { label: "close notebook", action: CloseNotebookAction }
         ]

renderNotebook :: GameData -> GameState -> String
renderNotebook gameData state =
  "Notebook\n"
    <> "people: " <> renderPeopleNotebook gameData state <> "\n"
    <> "evidence: " <> renderEvidenceNotebook gameData state <> "\n"
    <> "stories: " <> renderStoriesNotebook gameData state
