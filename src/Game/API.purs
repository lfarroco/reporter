module Game.API
  ( module Game.API.Types
  , module Game.API.Clock
  , module Game.API.Scoring
  , module Game.API.Trust
  , module Game.API.Notebook
  , module Game.API.StoryBuilder
  , resolveLocation
  , createInitialStateWithSeed
  , createInitialState
  , describeLocation
  , canMoveTo
  , leaveDialogueOptionsLast
  , waitMenuOptions
  , currentOptions
  , optionsText
  , addMetDialogue
  , addDiscoveredLead
  , addItem
  , addSelectedStoryLead
  , removeSelectedStoryLead
  , storyDraftLeadIds
  , removeStoryDraft
  , upsertStoryDraft
  , insightQuestionKey
  , normalizeInsightQuestionLabel
  , displayOptionLabel
  , displayOption
  , hasAskedInsightQuestion
  , addAskedInsightQuestion
  , addUnlockedLocationSecret
  , addResolvedStory
  , nextInvestigationSeed
  , pickInvestigationSecret
  , pickOutcome
  , activeOutcomeId
  , isActiveOutcome
  , renderNoticeBoard
  , speechLine
  , discoverLeadReply
  , discoverLead
  , gainItemReply
  , gainItem
  , selectedLeads
  , findDailyLead
  , activeDailyLeadRecord
  , clockMinutes
  , dailyLeadDeadlineMinutes
  , isDailyLeadExpiredForCurrentShift
  , renderDailyLeadInbox
  , renderDayEndReport
  , latestPublishedForStory
  , applyPublishConsequences
  , publishStory
  , applyAction
  , selectOption
  , handleChoiceInput
  , handleTextInput
  ) where

import Prelude

import Data.Array as Array
import Data.Foldable (elem, intercalate)
import Data.Int as Int
import Data.Maybe (Maybe(..))
import Data.String (Pattern(..))
import Data.String.Common as String
import Data.String.CodeUnits as CodeUnits

import Game.API.Types
import Game.API.Clock
import Game.API.Scoring
import Game.API.Trust
import Game.API.Notebook
import Game.API.StoryBuilder

resolveLocation :: GameData -> LocationId -> Location
resolveLocation gameData locationId =
  case gameData.findLocation locationId of
    Just location -> location
    Nothing ->
      { id: locationId
      , name: "Unknown"
      , connectsTo: []
      , dayDescription: "Nothing useful stands out here."
      , nightDescription: "Nothing useful stands out here in the dark."
      }


createInitialStateWithSeed :: Int -> GameData -> LocationId -> GameState
createInitialStateWithSeed seed gameData startLocationId =
  let
    base =
      { location: resolveLocation gameData startLocationId
      , timeOfDay: Day
      , currentHour: dayStartHour
      , currentMinute: dayStartMinute
      , activeDialogue: Nothing
      , activeDialogueNode: Nothing
      , notebookOpen: false
      , notebookSection: NotebookSections
      , storyBuilderOpen: false
      , metDialogues: []
      , npcTrust: []
      , reputationEvents: []
      , discoveredLeads: []
      , selectedStoryLeads: []
      , storyDrafts: []
      , inventory: []
      , credibility: 0.8
      , insight: 3
      , maxInsight: 5
      , coffeeBreaksToday: 0
      , emailInbox: []
      , activeDailyLead: Nothing
      , leadBoosts: []
      , npcPatience: []
      , dailyPublishedStories: []
      , winPending: false
      , gameOver: false
      , victoryAchieved: false
      , noticeBoard: []
      , activeStoryId: Nothing
      , publishConfirmPending: false
      , askedInsightQuestions: []
      , locationPeopleOpen: false
      , waitMenuOpen: false
      , unlockedLocationSecrets: []
      , investigationSeed: seed
      , resolvedStories: []
      , inboxSeededToday: false
      , activeStoryOutcomes: []
      }
  in
    Array.foldl
      ( \st story ->
          if Array.null story.outcomes then st
          else case pickOutcome story.outcomes st.investigationSeed of
            Nothing -> st
            Just { outcomeId, nextSeed } ->
              st
                { activeStoryOutcomes = st.activeStoryOutcomes <> [ { storyName: story.name, outcomeId } ]
                , investigationSeed = nextSeed
                }
      )
      base
      gameData.stories

createInitialState :: GameData -> LocationId -> GameState
createInitialState = createInitialStateWithSeed 17


describeLocation :: GameData -> GameState -> String
describeLocation gameData state@{ location, timeOfDay, activeDialogue, notebookOpen, storyBuilderOpen } =
  case activeDialogue, notebookOpen, storyBuilderOpen of
    Just dialogueId, _, _ ->
      "You are talking to " <> gameData.describeDialogue dialogueId <> " at " <> location.name <> "."

    Nothing, true, _ ->
      "You are reading your notebook at " <> location.name <> "."

    Nothing, false, true ->
      renderStoryBuilderScreen gameData state

    Nothing, false, false ->
      "Time: " <> describeTimeOfDay timeOfDay <> "\n"
        <> "Location: " <> location.name <> "\n"
        <> gameData.describeLocationFlavor state


canMoveTo :: LocationId -> GameState -> Boolean
canMoveTo destination { location } = elem destination location.connectsTo

leaveDialogueOptionsLast :: Array PlayerOption -> Array PlayerOption
leaveDialogueOptionsLast options =
  let
    nonLeaveOptions =
      Array.filter
        (\playerOption -> case playerOption.action of
            EndDialogueAction -> false
            _ -> true
        )
        options
    leaveOptions =
      Array.filter
        (\playerOption -> case playerOption.action of
            EndDialogueAction -> true
            _ -> false
        )
        options
  in
    nonLeaveOptions <> leaveOptions

waitMenuOptions :: Array PlayerOption
waitMenuOptions =
  [ { label: "⏳ wait 30 minutes", action: WaitAction 30 }
  , { label: "⏳ wait 1 hour", action: WaitAction 60 }
  , { label: "⏳ wait 4 hours", action: WaitAction 240 }
  , { label: "back", action: CloseWaitMenuAction }
  ]

currentOptions :: GameData -> GameState -> Array PlayerOption
currentOptions gameData state@{ activeDialogue, notebookOpen, notebookSection, storyBuilderOpen, locationPeopleOpen, waitMenuOpen, gameOver, victoryAchieved } =
  map (displayOption state) rawOptions
  where
  rawOptions =
    if gameOver || victoryAchieved then
      []
    else
      case activeDialogue, notebookOpen, storyBuilderOpen of
        Just dialogueId, _, _ ->
          leaveDialogueOptionsLast (gameData.dialogueOptions state dialogueId)

        Nothing, true, _ ->
          case notebookSection of
            NotebookSections ->
              [ { label: "people", action: ShowPeopleNotebookAction }
              , { label: "stories", action: ShowStoriesNotebookAction }
              , { label: "close notebook", action: CloseNotebookAction }
              ]
            NotebookPeople ->
              notebookPeopleOptions gameData state
            NotebookPerson _ ->
              [ { label: "back to people", action: BackToNotebookPeopleAction }
              , { label: "close notebook", action: CloseNotebookAction }
              ]
            NotebookStories ->
              notebookStoryOptions gameData state
            NotebookStory _ ->
              [ { label: "back to stories", action: BackToNotebookStoriesAction }
              , { label: "back", action: BackToNotebookSectionsAction }
              , { label: "close notebook", action: CloseNotebookAction }
              ]

        Nothing, false, true ->
          storyBuilderOptions gameData state

        Nothing, false, false ->
          if waitMenuOpen then
            waitMenuOptions
          else if locationPeopleOpen then
            gameData.locationPeopleOptions state
          else
            let
              locationSecrets = gameData.locationSecrets state
              visibleSecrets =
                Array.filter (\secret -> elem secret.key state.unlockedLocationSecrets) locationSecrets
              remainingSecrets =
                Array.filter (\secret -> not (elem secret.key state.unlockedLocationSecrets)) locationSecrets
              investigateOption =
                if Array.null remainingSecrets then
                  []
                else
                  [ { label: "investigate (✨1 IP)", action: InvestigateLocationAction } ]
            in
              gameData.locationOptions state
                <> map _.option visibleSecrets
                <> investigateOption
                <> [ { label: "view notebook", action: ViewNotebookAction } ]

optionsText :: GameData -> GameState -> String
optionsText gameData state =
  intercalate "\n"
    (Array.mapWithIndex
      (\index option -> show (index + 1) <> " " <> option.label)
      (currentOptions gameData state)
    )

addMetDialogue :: DialogueId -> Array DialogueId -> Array DialogueId
addMetDialogue dialogueId metDialogues =
  if elem dialogueId metDialogues then metDialogues else metDialogues <> [ dialogueId ]

addDiscoveredLead :: LeadId -> Array LeadId -> Array LeadId
addDiscoveredLead leadId discoveredLeads =
  if elem leadId discoveredLeads then discoveredLeads else discoveredLeads <> [ leadId ]

addItem :: ItemId -> Array ItemId -> Array ItemId
addItem itemId inventory =
  if elem itemId inventory then inventory else inventory <> [ itemId ]

addSelectedStoryLead :: LeadId -> Array LeadId -> Array LeadId
addSelectedStoryLead leadId selectedStoryLeads =
  if elem leadId selectedStoryLeads then selectedStoryLeads else selectedStoryLeads <> [ leadId ]

removeSelectedStoryLead :: LeadId -> Array LeadId -> Array LeadId
removeSelectedStoryLead leadId selectedStoryLeads =
  Array.filter (_ /= leadId) selectedStoryLeads

storyDraftLeadIds :: String -> Array StoryDraft -> Array LeadId
storyDraftLeadIds storyName storyDrafts =
  case Array.find (\draft -> draft.storyName == storyName) storyDrafts of
    Just draft -> draft.leadIds
    Nothing -> []

removeStoryDraft :: String -> Array StoryDraft -> Array StoryDraft
removeStoryDraft storyName storyDrafts =
  Array.filter (\draft -> draft.storyName /= storyName) storyDrafts

upsertStoryDraft :: String -> Array LeadId -> Array StoryDraft -> Array StoryDraft
upsertStoryDraft storyName leadIds storyDrafts =
  if Array.null leadIds then
    removeStoryDraft storyName storyDrafts
  else
    removeStoryDraft storyName storyDrafts <> [ { storyName, leadIds } ]


applyPublishConsequences :: Number -> Array Lead -> GameState -> GameState
applyPublishConsequences truth leads state =
  let
    sourceIds = sourceDialogueIds leads

    trustDelta =
      if truth >= 0.7 then
        0.1
      else
        -0.1

    credibilityDelta =
      if truth >= 0.7 then
        0.1
      else if truth < 0.5 then
        -0.1
      else
        0.0

    withTrust =
      Array.foldl
        (\nextState dialogueId -> adjustTrustWithReason dialogueId trustDelta "Story published impact" nextState)
        state
        sourceIds
    withWinFlag =
      withTrust
        { winPending = truth >= 0.9 && completenessScore leads >= 0.8
        }
  in
    adjustCredibility credibilityDelta withWinFlag

insightQuestionKey :: GameState -> String -> String
insightQuestionKey state label =
  let
    dialogueKey = case state.activeDialogue of
      Just (DialogueId dialogueId) -> dialogueId
      Nothing -> ""

    nodeKey = case state.activeDialogueNode of
      Just nodeId -> nodeId
      Nothing -> ""
  in
    dialogueKey <> "|" <> nodeKey <> "|" <> normalizeInsightQuestionLabel label

normalizeInsightQuestionLabel :: String -> String
normalizeInsightQuestionLabel label =
  case CodeUnits.stripSuffix (Pattern " IP)") label of
    Just withoutIpSuffix ->
      case CodeUnits.lastIndexOf (Pattern " (") withoutIpSuffix of
        Just suffixStart -> CodeUnits.take suffixStart withoutIpSuffix
        Nothing -> label
    Nothing -> label

displayOptionLabel :: GameState -> PlayerOption -> String
displayOptionLabel state option =
  case option.action of
    SpendIPAndSpeakAction _ _ ->
      if hasAskedInsightQuestion (insightQuestionKey state option.label) state then
        normalizeInsightQuestionLabel option.label
      else
        option.label

    SpendIPAndDiscoverLeadAction _ _ _ ->
      if hasAskedInsightQuestion (insightQuestionKey state option.label) state then
        normalizeInsightQuestionLabel option.label
      else
        option.label

    _ -> option.label

displayOption :: GameState -> PlayerOption -> PlayerOption
displayOption state option = option { label = displayOptionLabel state option }

hasAskedInsightQuestion :: String -> GameState -> Boolean
hasAskedInsightQuestion key state = elem key state.askedInsightQuestions

addAskedInsightQuestion :: String -> Array String -> Array String
addAskedInsightQuestion key askedInsightQuestions =
  if elem key askedInsightQuestions then askedInsightQuestions else askedInsightQuestions <> [ key ]

addUnlockedLocationSecret :: String -> Array String -> Array String
addUnlockedLocationSecret key unlockedLocationSecrets =
  if elem key unlockedLocationSecrets then unlockedLocationSecrets else unlockedLocationSecrets <> [ key ]

addResolvedStory :: String -> Array String -> Array String
addResolvedStory storyName resolvedStories =
  if elem storyName resolvedStories then resolvedStories else resolvedStories <> [ storyName ]

nextInvestigationSeed :: Int -> Int
nextInvestigationSeed seed = (seed * 73 + 41) `mod` 9973

pickInvestigationSecret :: Array LocationSecret -> Int -> Maybe { secret :: LocationSecret, nextSeed :: Int }
pickInvestigationSecret secrets seed =
  if Array.null secrets then
    Nothing
  else
    let
      nextSeed = nextInvestigationSeed seed
      index = nextSeed `mod` Array.length secrets
    in
      case Array.index secrets index of
        Just secret -> Just { secret, nextSeed }
        Nothing -> Nothing

pickOutcome :: Array StoryOutcome -> Int -> Maybe { outcomeId :: String, nextSeed :: Int }
pickOutcome outcomes seed =
  if Array.null outcomes then
    Nothing
  else
    let
      nextSeed = nextInvestigationSeed seed
      index = nextSeed `mod` Array.length outcomes
    in
      case Array.index outcomes index of
        Just outcome -> Just { outcomeId: outcome.id, nextSeed }
        Nothing -> Nothing

activeOutcomeId :: String -> GameState -> Maybe String
activeOutcomeId storyName state =
  map _.outcomeId (Array.find (\e -> e.storyName == storyName) state.activeStoryOutcomes)

isActiveOutcome :: String -> String -> GameState -> Boolean
isActiveOutcome storyName outcomeId state =
  activeOutcomeId storyName state == Just outcomeId

renderNoticeBoard :: GameState -> String
renderNoticeBoard { noticeBoard } =
  if Array.null noticeBoard then
    "Notice Board\nNo notices posted."
  else
    "Notice Board\n" <> intercalate "\n" (map (\line -> "- " <> line) noticeBoard)


speechLine :: String -> String
speechLine line = "💬 " <> line

discoverLeadReply :: GameData -> LeadId -> String -> GameState -> String
discoverLeadReply gameData leadId baseReply state =
  if elem leadId state.discoveredLeads then
    baseReply
  else
    case gameData.findLead leadId of
      Just lead -> baseReply <> "\n💡 New lead discovered: " <> lead.description
      Nothing -> baseReply

discoverLead :: GameData -> LeadId -> String -> GameState -> StepResult
discoverLead gameData leadId baseReply state =
  let
    isNew = not (elem leadId state.discoveredLeads)
    nextState = state
      { discoveredLeads = addDiscoveredLead leadId state.discoveredLeads
      , insight = if isNew then min state.maxInsight (state.insight + 1) else state.insight
      }
  in
    { state: nextState
    , reply: discoverLeadReply gameData leadId baseReply state
    }

gainItemReply :: GameData -> ItemId -> String -> GameState -> String
gainItemReply gameData itemId baseReply state =
  if elem itemId state.inventory then
    baseReply
  else
    baseReply <> "\nNew item acquired: " <> gameData.itemName itemId

gainItem :: GameData -> ItemId -> String -> GameState -> StepResult
gainItem gameData itemId baseReply state =
  { state: state { inventory = addItem itemId state.inventory }
  , reply: gainItemReply gameData itemId baseReply state
  }

selectedLeads :: GameData -> GameState -> Array Lead
selectedLeads gameData { selectedStoryLeads } =
  Array.mapMaybe gameData.findLead selectedStoryLeads

findDailyLead :: DailyLeadId -> Array DailyLead -> Maybe DailyLead
findDailyLead dailyLeadId inbox =
  Array.find (\lead -> lead.id == dailyLeadId) inbox

activeDailyLeadRecord :: GameState -> Maybe DailyLead
activeDailyLeadRecord state =
  case state.activeDailyLead of
    Just dailyLeadId -> findDailyLead dailyLeadId state.emailInbox
    Nothing -> Nothing

clockMinutes :: GameState -> Int
clockMinutes state = state.currentHour * 60 + state.currentMinute

dailyLeadDeadlineMinutes :: DailyLead -> Int
dailyLeadDeadlineMinutes dailyLead = dailyLead.deadlineHour * 60 + dailyLead.deadlineMinute

isDailyLeadExpiredForCurrentShift :: GameState -> DailyLead -> Boolean
isDailyLeadExpiredForCurrentShift state dailyLead =
  clockMinutes state > dailyLeadDeadlineMinutes dailyLead


renderDailyLeadInbox :: GameState -> String
renderDailyLeadInbox state =
  let
    inboxLines =
      map
        (\dailyLead ->
          "- " <> dailyLead.title
            <> " [story: " <> dailyLead.storyName <> "]"
        )
        state.emailInbox
  in
    "Inbox\n" <> if Array.null inboxLines then "- empty" else intercalate "\n" inboxLines


renderDayEndReport :: GameData -> GameState -> String
renderDayEndReport gameData state =
  let
    stories = state.dailyPublishedStories
  in
    if Array.null stories then
      ""
    else
      intercalate "\n\n"
        (Array.mapWithIndex
          (\idx story ->
            "— Story " <> show (idx + 1) <> "\n"
              <> "Story name: " <> case story.storyName of
                  Just name -> name
                  Nothing -> "unassigned"
              <> "\n"
              <> intercalate "\n"
                (Array.mapMaybe
                  (\leadId -> do
                    lead <- gameData.findLead leadId
                    let
                      verdict = case lead.supportsOrContradicts of
                        Supports -> "TRUE!"
                        Neutral -> "UNCLEAR"
                        Refutes -> "FALSE!"

                      impactValue = Int.round (leadInformationPercent lead / 10.0)
                      impactSign = case lead.supportsOrContradicts of
                        Supports -> "+"
                        Neutral -> "~"
                        Refutes -> "-"
                    pure ("- " <> lead.description <> " | " <> verdict <> " " <> impactSign <> show impactValue)
                  )
                  story.leads
                )
          )
          stories
        )

latestPublishedForStory :: String -> Array PublishedStory -> Maybe PublishedStory
latestPublishedForStory storyName stories =
  Array.find (\story -> story.storyName == Just storyName) (Array.reverse stories)

formatScore :: Number -> String
formatScore value =
  show (Int.toNumber (Int.round (value * 100.0)) / 100.0)

publishStory :: GameData -> GameState -> StepResult
publishStory gameData state =
  let
    leads = selectedLeadsForActiveStory gameData state
    storyOutcomes =
      case state.activeStoryId of
        Just storyName ->
          case Array.find (\s -> s.name == storyName) gameData.stories of
            Just story -> story.outcomes
            Nothing -> []
        Nothing -> []
    scoringLeads =
      case state.activeStoryId of
        Just storyName -> outcomeAdjustedLeads storyName state storyOutcomes leads
        Nothing -> leads
    truth = truthScore scoringLeads
    completeness = completenessScore leads
  in
    if Array.null leads then
      { state
      , reply: "Select at least one lead before publishing."
      }
    else if isLowConfidencePublish truth completeness && not state.publishConfirmPending then
      { state: state { publishConfirmPending = true }
      , reply:
          "This draft looks risky to publish.\n"
            <> "truth: " <> formatScore truth <> "\n"
            <> "completeness: " <> formatScore completeness <> "\n"
            <> "Choose 'publish anyway' to proceed or 'keep editing' to revise."
      }
    else
      let
        story =
          { storyName: state.activeStoryId
          , leads: map (\lead -> lead.id) leads
          , publishedHour: state.currentHour
          , publishedMinute: state.currentMinute
          }
        sourceIds = sourceDialogueIds leads
        sourceNames = intercalate ", " (map gameData.describeDialogue sourceIds)
        trustDelta = if truth >= 0.7 then 0.1 else -0.1
        withConsequences = applyPublishConsequences truth leads state
        withResolvedStories =
          case state.activeStoryId of
            Just storyName | truth >= 0.7 -> addResolvedStory storyName withConsequences.resolvedStories
            _ -> withConsequences.resolvedStories
        isResolved =
          case state.activeStoryId of
            Just storyName -> elem storyName withResolvedStories
            Nothing -> false
        allStoriesResolved =
          not (Array.null gameData.stories)
            && Array.all (\s -> elem s.name withResolvedStories) gameData.stories
        nextWinPending =
          if Array.length gameData.stories > 1 then
            state.winPending || allStoriesResolved
          else
            withConsequences.winPending
        credibilityDelta = withConsequences.credibility - state.credibility
        withStorageState = withConsequences
          { dailyPublishedStories = state.dailyPublishedStories <> [ story ]
          , storyBuilderOpen = false
          , selectedStoryLeads = []
          , activeStoryId = Nothing
          , publishConfirmPending = false
          , winPending = nextWinPending
          , storyDrafts =
              case state.activeStoryId of
                Just storyName -> removeStoryDraft storyName state.storyDrafts
                Nothing -> state.storyDrafts
          , resolvedStories = withResolvedStories
          }
        finaleHint =
          if Array.length gameData.stories > 1 && nextWinPending then
            "\nAll stories resolved! Sleep in your office to wrap up the edition."
          else
            ""
      in
        { state: withStorageState
        , reply:
            "Story published.\n"
              <> "truth: " <> formatScore truth <> "\n"
              <> "completeness: " <> formatScore completeness <> "\n"
                <> "credibility: " <> formatScore withConsequences.credibility <> " (" <> formatSignedTenth credibilityDelta <> ")\n"
                <> "source trust: " <> formatSignedTenth trustDelta <> (if Array.null sourceIds then " (none)" else " (" <> sourceNames <> ")") <> "\n"
              <> "story status: " <> (if isResolved then "resolved" else "developing") <> "\n"
              <> "risk signal: " <> publishRiskLabel truth completeness
              <> finaleHint
        }

applyAction :: GameData -> Maybe String -> OptionAction -> GameState -> StepResult
applyAction gameData selectedLabel action state =
  let
    selectedOptionLabel = case selectedLabel of
      Just label -> label
      Nothing -> "unknown"
  in
  case action of
    MoveToAction destination ->
      if canMoveTo destination state then
        let
          destinationLocation = resolveLocation gameData destination
        in
          addTimeCost 15
            { state:
                state
                  { location = destinationLocation
                  , activeDialogue = Nothing
                  , activeDialogueNode = Nothing
                  , notebookOpen = false
                  , notebookSection = NotebookSections
                  , storyBuilderOpen = false
                  , activeStoryId = Nothing
                  , locationPeopleOpen = false
                  , waitMenuOpen = false
                  }
            , reply: "You move to " <> destinationLocation.name <> "."
            }
      else
        { state
        , reply: "You cannot move there right now."
        }

    SleepAction ->
      let
        nextTimeOfDay = case state.timeOfDay of
          Day -> Night
          Night -> Day

        nextLabel = String.toLower (describeTimeOfDay nextTimeOfDay)

        noPublicationDelta =
          if state.timeOfDay == Day && Array.null state.dailyPublishedStories then
            -0.1
          else
            0.0
        credibilityAfterDay = adjustCredibility noPublicationDelta state

        afterSleep = credibilityAfterDay
          { timeOfDay = nextTimeOfDay
          , currentHour = if nextTimeOfDay == Day then dayStartHour else dayEndHour
          , currentMinute = if nextTimeOfDay == Day then dayStartMinute else dayEndMinute
          , waitMenuOpen = false
          , insight = min credibilityAfterDay.maxInsight (credibilityAfterDay.insight + 3)
          , coffeeBreaksToday = 0
          , npcPatience = []
          , dailyPublishedStories = []
          , emailInbox = []
          , inboxSeededToday = false
          }

        endgameState =
          if isAtOrBelowZero afterSleep.credibility then
            afterSleep
              { credibility = 0.0
              , gameOver = true
              , winPending = false
              }
          else if afterSleep.winPending then
            afterSleep
              { victoryAchieved = true
              , winPending = false
              }
          else
            afterSleep

        endgameLine =
          if endgameState.gameOver then
            "\nYou've been fired. Game Over."
          else if endgameState.victoryAchieved then
            "\nYour story breaks the case wide open. Career advances!"
          else
            ""

        dayReportHeader =
          if Array.null state.dailyPublishedStories then
            if state.timeOfDay == Day then
              "No stories were filed today.\nDaily publication penalty: " <> formatSignedTenth noPublicationDelta <> "\n"
            else
              ""
          else
            renderDayEndReport gameData state <> "\n"
      in
        { state: endgameState
        , reply:
            dayReportHeader
              <> "You sleep for a while. It is now " <> nextLabel <> "."
              <> endgameLine
        }

    CheckEmailAction ->
      { state
      , reply: renderDailyLeadInbox state
      }

    OpenWaitMenuAction ->
      { state: state { waitMenuOpen = true }
      , reply: "How long do you want to wait?"
      }

    CloseWaitMenuAction ->
      { state: state { waitMenuOpen = false }
      , reply: "Back to the area."
      }

    SetActiveDailyLeadAction dailyLeadId ->
      case findDailyLead dailyLeadId state.emailInbox of
        Just dailyLead ->
          { state
          , reply: "Story tip noted: " <> dailyLead.title
          }
        Nothing ->
          { state
          , reply: "That story tip is no longer in your inbox."
          }

    WaitAction minutes ->
      let
        safeMinutes = max 0 minutes
        nextState = (advanceTime safeMinutes state) { waitMenuOpen = false }
      in
        { state: nextState
        , reply: "You wait for " <> show safeMinutes <> " minutes. Time now: " <> clockLabel nextState <> "."
        }

    CoffeeBreakAction ->
      let
        recoveredInsight = if state.coffeeBreaksToday < 2 then 1 else 0
        nextState =
          advanceTime 20
            ( state
                { insight = min state.maxInsight (state.insight + recoveredInsight)
                , coffeeBreaksToday = state.coffeeBreaksToday + 1
                }
            )
        recoveryLine =
          if recoveredInsight > 0 then
            "The coffee cuts through the fog. +1 insight."
          else
            "The caffeine keeps you moving, but it does not sharpen your thinking further today."
      in
        { state: nextState
        , reply: recoveryLine <> " Time now: " <> clockLabel nextState <> "."
        }

    ReadNoticeBoardAction ->
      { state
      , reply: renderNoticeBoard state
      }

    StartDialogueAction dialogueId ->
      { state:
          state
            { activeDialogue = Just dialogueId
            , activeDialogueNode = Nothing
            , notebookOpen = false
            , metDialogues = addMetDialogue dialogueId state.metDialogues
            }
      , reply: speechLine (gameData.dialogueGreeting dialogueId)
      }

    SetDialogueNodeAction nodeId line ->
      addTimeCost 10
        { state: state { activeDialogueNode = Just nodeId }
        , reply: speechLine line
        }

    ClearDialogueNodeAction line ->
      addTimeCost 10
        { state: state { activeDialogueNode = Nothing }
        , reply: speechLine line
        }

    SpendIPAndSpeakAction cost line ->
      let
        questionWasAsked = case selectedLabel of
          Just label -> hasAskedInsightQuestion (insightQuestionKey state label) state
          Nothing -> false
      in
        if questionWasAsked then
          addTimeCost 10
            { state
            , reply: speechLine line
            }
      else if state.insight >= cost then
        let
          nextAskedQuestions = case selectedLabel of
            Just label -> addAskedInsightQuestion (insightQuestionKey state label) state.askedInsightQuestions
            Nothing -> state.askedInsightQuestions
        in
          addTimeCost 10
            { state: state { insight = state.insight - cost, askedInsightQuestions = nextAskedQuestions }
            , reply: speechLine line
            }
      else
        { state
        , reply: "You don't feel you have enough leverage to ask that right now."
        }

    SpendIPAndDiscoverLeadAction cost line leadId ->
      let
        questionWasAsked = case selectedLabel of
          Just label -> hasAskedInsightQuestion (insightQuestionKey state label) state
          Nothing -> false
      in
        if questionWasAsked then
          addTimeCost 10 (discoverLead gameData leadId (speechLine line) state)
        else if state.insight >= cost then
          let
            nextAskedQuestions = case selectedLabel of
              Just label -> addAskedInsightQuestion (insightQuestionKey state label) state.askedInsightQuestions
              Nothing -> state.askedInsightQuestions
            spentState = state { insight = state.insight - cost, askedInsightQuestions = nextAskedQuestions }
          in
            addTimeCost 10 (discoverLead gameData leadId (speechLine line) spentState)
        else
          { state
          , reply: "You don't feel you have enough leverage to ask that right now."
          }

    SpendPatienceAndSpeakAction dialogueId cost line ->
      let
        remaining = patienceFor dialogueId state - cost
        nextState = depletePatience dialogueId cost state
      in
        if remaining <= 0 then
          addTimeCost 10
            { state: nextState { activeDialogue = Nothing, activeDialogueNode = Nothing }
            , reply: speechLine line <> "\nThey've had enough questions for now."
            }
        else
          addTimeCost 10
            { state: nextState
            , reply: speechLine line
            }

    OpenLocationPeopleAction ->
      { state: state { locationPeopleOpen = true }
      , reply: "Who would you like to speak to?"
      }

    CloseLocationPeopleAction ->
      { state: state { locationPeopleOpen = false }
      , reply: "Back to the area."
      }

    InvestigateLocationAction ->
      let
        locationSecrets = gameData.locationSecrets state
        remainingSecrets =
          Array.filter (\secret -> not (elem secret.key state.unlockedLocationSecrets)) locationSecrets
      in
        if Array.null remainingSecrets then
          { state
          , reply: "You don't spot any new angles to investigate here."
          }
        else if state.insight >= 1 then
          case pickInvestigationSecret remainingSecrets state.investigationSeed of
            Just picked ->
              let
                withCost =
                  state
                    { insight = state.insight - 1
                    , investigationSeed = picked.nextSeed
                    , unlockedLocationSecrets = addUnlockedLocationSecret picked.secret.key state.unlockedLocationSecrets
                    }
                discovered = applyAction gameData (Just picked.secret.option.label) picked.secret.option.action withCost
                withInvestigationTime = advanceTime 20 withCost
                finalState =
                  discovered.state
                    { currentHour = withInvestigationTime.currentHour
                    , currentMinute = withInvestigationTime.currentMinute
                    , timeOfDay = withInvestigationTime.timeOfDay
                    }
              in
                { state: finalState
                , reply: "You investigate the area and uncover something new.\n" <> discovered.reply
                }

            Nothing ->
              { state
              , reply: "You don't spot any new angles to investigate here."
              }
        else
          { state
          , reply: "You don't have enough insight to investigate right now."
          }

    SpeakAction line ->
      addTimeCost 10
        { state
        , reply: speechLine line
        }

    SpeakAndDiscoverLeadAction line leadId ->
      addTimeCost 10 (discoverLead gameData leadId (speechLine line) state)

    SpeakAndGainItemAction line itemId ->
      addTimeCost 10 (gainItem gameData itemId (speechLine line) state)

    SpeakAndAdjustTrustAction dialogueId delta line ->
      addTimeCost 10
        { state: adjustTrustWithReason dialogueId delta ("Conversation choice: " <> selectedOptionLabel) state
        , reply: speechLine line
        }

    SpeakAdjustTrustAndGainItemAction dialogueId delta line itemId ->
      let
        nextState = adjustTrustWithReason dialogueId delta ("Conversation choice: " <> selectedOptionLabel) state
      in
        addTimeCost 10 (gainItem gameData itemId (speechLine line) nextState)

    SpeakAdjustTrustAndDiscoverLeadAction dialogueId delta line leadId ->
      let
        nextState = adjustTrustWithReason dialogueId delta ("Conversation choice: " <> selectedOptionLabel) state
      in
        addTimeCost 10 (discoverLead gameData leadId (speechLine line) nextState)

    UseCameraAction line leadId ->
      addTimeCost 15 (discoverLead gameData leadId line state)

    OpenStoryBuilderAction ->
      { state: state { storyBuilderOpen = true, notebookOpen = false, notebookSection = NotebookSections, activeStoryId = Nothing }
      , reply: "Notebook opened. Select a story to work on."
      }

    OpenStoryForEditingAction storyName ->
      let
        draftLeads = storyDraftLeadIds storyName state.storyDrafts
        draftState = state { activeStoryId = Just storyName, selectedStoryLeads = draftLeads, publishConfirmPending = false }
      in
        { state: draftState
        , reply:
            "Editing story: " <> storyName <> ". Select leads to include.\n"
              <> selectionProgressLine gameData draftState
              <> "\n"
              <> draftPreviewLine gameData draftState
        }

    BackToStoryListAction ->
      let
        nextDrafts =
          case state.activeStoryId of
            Just storyName -> upsertStoryDraft storyName state.selectedStoryLeads state.storyDrafts
            Nothing -> state.storyDrafts
      in
        { state: state { activeStoryId = Nothing, selectedStoryLeads = [], publishConfirmPending = false, storyDrafts = nextDrafts }
        , reply: "Back to story list."
        }

    SelectStoryLeadAction leadId ->
      if elem leadId state.discoveredLeads then
        let
          nextSelected = addSelectedStoryLead leadId state.selectedStoryLeads
          nextDrafts =
            case state.activeStoryId of
              Just storyName -> upsertStoryDraft storyName nextSelected state.storyDrafts
              Nothing -> state.storyDrafts
          nextState = state { selectedStoryLeads = nextSelected, publishConfirmPending = false, storyDrafts = nextDrafts }
        in
          { state: nextState
          , reply: selectionFeedbackReply gameData "Lead selected for story." nextState
          }
      else
        { state
        , reply: "You cannot select a lead you have not discovered."
        }

    BoostLeadAction leadId insightSpent ->
      if not (elem leadId state.selectedStoryLeads) then
        { state
        , reply: "Select that lead in the story draft before boosting it."
        }
      else if insightSpent <= 0 then
        { state
        , reply: "Boost spend must be positive."
        }
      else if state.insight < insightSpent then
        { state
        , reply: "You do not have enough insight to boost this lead right now."
        }
      else
        let
          currentBoost = leadBoostFor leadId state
          delta = leadBoostDelta currentBoost insightSpent
          nextBoost = min leadBoostCap (currentBoost + delta)
          nextState =
            state
              { insight = state.insight - insightSpent
              , leadBoosts = setLeadBoost leadId nextBoost state.leadBoosts
              }
        in
          { state: nextState
          , reply:
              "You refine the lead framing for publication."
                <> "\nLead boost: " <> show currentBoost <> " -> " <> show nextBoost
                <> "\nInsight remaining: " <> show nextState.insight
          }

    DeselectStoryLeadAction leadId ->
      let
        nextSelected = removeSelectedStoryLead leadId state.selectedStoryLeads
        nextDrafts =
          case state.activeStoryId of
            Just storyName -> upsertStoryDraft storyName nextSelected state.storyDrafts
            Nothing -> state.storyDrafts
        nextState = state { selectedStoryLeads = nextSelected, publishConfirmPending = false, storyDrafts = nextDrafts }
      in
        { state: nextState
        , reply: selectionFeedbackReply gameData "Lead removed from story." nextState
        }

    PublishStoryAction ->
      addTimeCost 30 (publishStory gameData state)

    ConfirmPublishStoryAction ->
      addTimeCost 30 (publishStory gameData (state { publishConfirmPending = true }))

    CancelPublishStoryAction ->
      { state: state { publishConfirmPending = false }
      , reply: "Kept as draft. Continue editing your leads."
      }

    CloseStoryBuilderAction ->
      let
        nextDrafts =
          case state.activeStoryId of
            Just storyName -> upsertStoryDraft storyName state.selectedStoryLeads state.storyDrafts
            Nothing -> state.storyDrafts
      in
        { state: state { storyBuilderOpen = false, selectedStoryLeads = [], activeStoryId = Nothing, publishConfirmPending = false, storyDrafts = nextDrafts }
        , reply: "You close the notebook."
        }

    EndDialogueAction ->
      { state: state { activeDialogue = Nothing, activeDialogueNode = Nothing, locationPeopleOpen = false }
      , reply: "You end the conversation."
      }

    ViewNotebookAction ->
      { state: state { notebookOpen = true, notebookSection = NotebookSections }
      , reply: "Notebook opened. Choose a section."
      }

    ShowPeopleNotebookAction ->
      { state: state { notebookSection = NotebookPeople }
      , reply: "People\n" <> renderPeopleNotebook gameData state
      }

    OpenNotebookPersonAction dialogueId ->
      { state: state { notebookSection = NotebookPerson dialogueId }
      , reply: "Person\n" <> renderNotebookPerson gameData state dialogueId
      }

    BackToNotebookPeopleAction ->
      { state: state { notebookSection = NotebookPeople }
      , reply: "People\n" <> renderPeopleNotebook gameData state
      }

    ShowStoriesNotebookAction ->
      { state: state { notebookSection = NotebookStories }
      , reply: "Stories\n" <> renderStoriesNotebook gameData state
      }

    OpenNotebookStoryAction storyName ->
      { state: state { notebookSection = NotebookStory storyName }
      , reply: "Story\n" <> renderNotebookStory gameData state storyName
      }

    BackToNotebookSectionsAction ->
      { state: state { notebookSection = NotebookSections }
      , reply: "Notebook sections. Choose a section."
      }

    BackToNotebookStoriesAction ->
      { state: state { notebookSection = NotebookStories }
      , reply: "Stories\n" <> renderStoriesNotebook gameData state
      }

    CloseNotebookAction ->
      { state: state { notebookOpen = false, notebookSection = NotebookSections }
      , reply: "You close the notebook."
      }

selectOption :: GameData -> Int -> GameState -> StepResult
selectOption gameData pickedIndex state =
  case Array.index (currentOptions gameData state) (pickedIndex - 1) of
    Nothing ->
      { state
      , reply: "Invalid option. Available options:\n" <> optionsText gameData state
      }

    Just selected ->
      applyAction gameData (Just selected.label) selected.action state

handleChoiceInput :: GameData -> Int -> GameState -> StepResult
handleChoiceInput = selectOption

handleTextInput :: GameData -> String -> GameState -> StepResult
handleTextInput gameData _ state =
  { state
  , reply: "Text parsing is disabled. Pick one of the available options instead:\n" <> optionsText gameData state
  }
