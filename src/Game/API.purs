module Game.API where

import Prelude

import Data.Array as Array
import Data.Foldable (elem, intercalate)
import Data.Int as Int
import Data.Maybe (Maybe(..))
import Data.String (Pattern(..))
import Data.String.Common as String
import Data.String.CodeUnits as CodeUnits

newtype LocationId = LocationId String

derive instance eqLocationId :: Eq LocationId

data TimeOfDay
  = Day
  | Night

derive instance eqTimeOfDay :: Eq TimeOfDay

type Location =
  { id :: LocationId
  , name :: String
  , connectsTo :: Array LocationId
  , dayDescription :: String
  , nightDescription :: String
  }

newtype DialogueId = DialogueId String

derive instance eqDialogueId :: Eq DialogueId

instance showDialogueId :: Show DialogueId where
  show (DialogueId id) = "DialogueId(" <> id <> ")"

newtype LeadId = LeadId String

derive instance eqLeadId :: Eq LeadId

newtype ItemId = ItemId String

derive instance eqItemId :: Eq ItemId

newtype HypothesisId = HypothesisId String

derive instance eqHypothesisId :: Eq HypothesisId

newtype DailyLeadId = DailyLeadId String

derive instance eqDailyLeadId :: Eq DailyLeadId

data LeadType
  = InterviewLead
  | ObservationLead
  | PhotoLead
  | DocumentLead

data Support
  = Supports
  | Refutes
  | Neutral

derive instance eqSupport :: Eq Support

data StoryDimension
  = WhoDimension
  | WhatDimension
  | WhenDimension
  | WhereDimension
  | HowDimension

derive instance eqStoryDimension :: Eq StoryDimension

type Lead =
  { id :: LeadId
  , description :: String
  , leadType :: LeadType
  , reliability :: Number
  , falseLead :: Boolean
  , restricted :: Boolean
  , source :: String
  , sourceDialogueId :: Maybe DialogueId
  , relatedTo :: Array HypothesisId
  , dimensions :: Array StoryDimension
  , supportsOrContradicts :: Support
  }

type Hypothesis =
  { id :: HypothesisId
  , description :: String
  }

data OptionAction
  = MoveToAction LocationId
  | SleepAction
  | OpenWaitMenuAction
  | CloseWaitMenuAction
  | WaitAction Int
  | CoffeeBreakAction
  | CheckEmailAction
  | SetActiveDailyLeadAction DailyLeadId
  | ReadNoticeBoardAction
  | StartDialogueAction DialogueId
  | SetDialogueNodeAction String String
  | ClearDialogueNodeAction String
  | SpeakAction String
  | SpeakAndDiscoverLeadAction String LeadId
  | SpeakAndGainItemAction String ItemId
  | SpeakAndAdjustTrustAction DialogueId Number String
  | SpeakAdjustTrustAndGainItemAction DialogueId Number String ItemId
  | SpeakAdjustTrustAndDiscoverLeadAction DialogueId Number String LeadId
  | UseCameraAction String LeadId
  | OpenStoryBuilderAction
  | OpenStoryForEditingAction String
  | BackToStoryListAction
  | SelectStoryLeadAction LeadId
  | BoostLeadAction LeadId Int
  | DeselectStoryLeadAction LeadId
  | PublishStoryAction
  | ConfirmPublishStoryAction
  | CancelPublishStoryAction
  | CloseStoryBuilderAction
  | EndDialogueAction
  | ViewNotebookAction
  | ShowPeopleNotebookAction
  | OpenNotebookPersonAction DialogueId
  | BackToNotebookPeopleAction
  | ShowEvidenceNotebookAction
  | ShowStoriesNotebookAction
  | OpenNotebookStoryAction String
  | BackToNotebookSectionsAction
  | BackToNotebookStoriesAction
  | CloseNotebookAction
  | SpendIPAndSpeakAction Int String
  | SpendPatienceAndSpeakAction DialogueId Int String
  | OpenLocationPeopleAction
  | CloseLocationPeopleAction
  | InvestigateLocationAction

data NotebookSection
  = NotebookSections
  | NotebookPeople
  | NotebookPerson DialogueId
  | NotebookEvidence
  | NotebookStories
  | NotebookStory String

type PlayerOption =
  { label :: String
  , action :: OptionAction
  }

type LocationSecret =
  { key :: String
  , option :: PlayerOption
  }

type StoryInfo =
  { name :: String
  , leadIds :: Array LeadId
  }

type GameData =
  { findLocation :: LocationId -> Maybe Location
  , findLead :: LeadId -> Maybe Lead
  , hypotheses :: Array Hypothesis
  , stories :: Array StoryInfo
  , itemName :: ItemId -> String
  , describeLocationFlavor :: GameState -> String
  , locationOptions :: GameState -> Array PlayerOption
  , locationSecrets :: GameState -> Array LocationSecret
  , dialogueOptions :: GameState -> DialogueId -> Array PlayerOption
  , locationPeopleOptions :: GameState -> Array PlayerOption
  , describeDialogue :: DialogueId -> String
  , dialogueGreeting :: DialogueId -> String
  , notebookEntryForDialogue :: DialogueId -> String
  }

type NPCTrust =
  { dialogueId :: DialogueId
  , trust :: Number
  }

type ReputationEvent =
  { dialogueId :: DialogueId
  , delta :: Number
  , reason :: String
  }

type PublishedStory =
  { storyName :: Maybe String
  , leads :: Array LeadId
  , truth :: Number
  , coherence :: Number
  , completeness :: Number
  , publishedHour :: Int
  , publishedMinute :: Int
  }

type DailyLead =
  { id :: DailyLeadId
  , title :: String
  , storyName :: String
  , deadlineHour :: Int
  , deadlineMinute :: Int
  , minimumDimensions :: Int
  , minimumInformationScore :: Number
  , bonusObjective :: Maybe String
  }

type LeadBoost =
  { leadId :: LeadId
  , boost :: Number
  }

type StoryDraft =
  { storyName :: String
  , leadIds :: Array LeadId
  }

type GameState =
  { location :: Location
  , timeOfDay :: TimeOfDay
  , currentHour :: Int
  , currentMinute :: Int
  , activeDialogue :: Maybe DialogueId
  , activeDialogueNode :: Maybe String
  , notebookOpen :: Boolean
  , notebookSection :: NotebookSection
  , storyBuilderOpen :: Boolean
  , metDialogues :: Array DialogueId
  , npcTrust :: Array NPCTrust
  , reputationEvents :: Array ReputationEvent
  , discoveredLeads :: Array LeadId
  , selectedStoryLeads :: Array LeadId
  , storyDrafts :: Array StoryDraft
  , inventory :: Array ItemId
  , credibility :: Number
  , insight :: Int
  , maxInsight :: Int
  , coffeeBreaksToday :: Int
  , emailInbox :: Array DailyLead
  , activeDailyLead :: Maybe DailyLeadId
  , leadBoosts :: Array LeadBoost
  , npcPatience :: Array { dialogueId :: DialogueId, patience :: Int }
  , dailyPublishedStories :: Array PublishedStory
  , winPending :: Boolean
  , gameOver :: Boolean
  , victoryAchieved :: Boolean
  , noticeBoard :: Array String
  , activeStoryId :: Maybe String
  , publishConfirmPending :: Boolean
  , askedInsightQuestions :: Array String
  , locationPeopleOpen :: Boolean
  , waitMenuOpen :: Boolean
  , unlockedLocationSecrets :: Array String
  , investigationSeed :: Int
  , resolvedStories :: Array String
  , inboxSeededToday :: Boolean
  }

type StepResult =
  { state :: GameState
  , reply :: String
  }

createInitialState :: GameData -> LocationId -> GameState
createInitialState gameData startLocationId =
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
  , emailInbox: [ defaultDailyLead ]
  , activeDailyLead: Nothing
  , leadBoosts: []
  , npcPatience: []
  , dailyPublishedStories: []
  , winPending: false
  , gameOver: false
  , victoryAchieved: false
  , noticeBoard: [ "Lead: Noise complaint at the marina last night." ]
  , activeStoryId: Nothing
  , publishConfirmPending: false
  , askedInsightQuestions: []
  , locationPeopleOpen: false
  , waitMenuOpen: false
  , unlockedLocationSecrets: []
  , investigationSeed: 17
  , resolvedStories: []
  , inboxSeededToday: true
  }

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

describeTimeOfDay :: TimeOfDay -> String
describeTimeOfDay timeOfDay =
  case timeOfDay of
    Day -> "Day"
    Night -> "Night"

dayStartHour :: Int
dayStartHour = 8

dayStartMinute :: Int
dayStartMinute = 0

dayEndHour :: Int
dayEndHour = 22

dayEndMinute :: Int
dayEndMinute = 0

defaultDailyLead :: DailyLead
defaultDailyLead =
  { id: DailyLeadId "daily-marina-check"
  , title: "Morning Inbox: verify marina movement claims"
  , storyName: "Marina Smuggling"
  , deadlineHour: 18
  , deadlineMinute: 0
  , minimumDimensions: 3
  , minimumInformationScore: 60.0
  , bonusObjective: Just "Include at least one photo lead if possible."
  }

minutesPerDay :: Int
minutesPerDay = 24 * 60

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

describeLocation :: GameData -> GameState -> String
describeLocation gameData state@{ location, timeOfDay, activeDialogue, notebookOpen, storyBuilderOpen } =
  case activeDialogue, notebookOpen, storyBuilderOpen of
    Just dialogueId, _, _ ->
      "You are talking to the " <> gameData.describeDialogue dialogueId <> " in the " <> String.toLower location.name <> "."

    Nothing, true, _ ->
      "You are reading your notebook in the " <> String.toLower location.name <> "."

    Nothing, false, true ->
      renderStoryBuilderScreen gameData state

    Nothing, false, false ->
      "Time: " <> describeTimeOfDay timeOfDay <> "\n"
        <> "Location: " <> location.name <> "\n"
        <> gameData.describeLocationFlavor state

renderStoryDimension :: StoryDimension -> String
renderStoryDimension dimension =
  case dimension of
    WhoDimension -> "who"
    WhatDimension -> "what"
    WhenDimension -> "when"
    WhereDimension -> "where"
    HowDimension -> "how"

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

clampPercent :: Number -> Number
clampPercent value = max 0.0 (min 100.0 value)

infoMeterBar :: Number -> String
infoMeterBar score =
  let
    normalized = clampPercent score
    filled = Int.round (normalized / 10.0)
    cells = Array.range 1 10
  in
    "["
      <> intercalate "" (map (\cell -> if cell <= filled then "#" else "-") cells)
      <> "]"

storyBuilderAssignmentLines :: GameState -> String -> Array Lead -> Array String
storyBuilderAssignmentLines state storyName leads =
  let
    info = informationScore state leads
    covered = coveredDimensionCount leads
  in
    case activeDailyLeadForStory storyName state of
      Just dailyLead ->
        let
          ready = meetsDailyLeadRequirements dailyLead state leads
          missingDimensions = max 0 (dailyLead.minimumDimensions - covered)
          missingInfo = max 0.0 (dailyLead.minimumInformationScore - info)
        in
          [ "Publication minimum: " <> show dailyLead.minimumDimensions <> " dimensions, " <> show dailyLead.minimumInformationScore <> " info"
          , "Information: " <> infoMeterBar info <> " " <> show info <> "/100"
              <> if ready then
                  " (ready)"
                else
                  " (need +" <> show missingInfo <> ")"
          , "Dimension coverage: " <> show covered <> "/5"
              <> if ready || missingDimensions == 0 then
                  ""
                else
                  " (need +" <> show missingDimensions <> ")"
          ]

      Nothing ->
        [ "Publication minimum: no active assignment gate"
        , "Information: " <> infoMeterBar info <> " " <> show info <> "/100"
        , "Dimension coverage: " <> show covered <> "/5"
        ]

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
          <> activeAssignmentLine state
          <> "\nChoose a story to work on."

      Just storyName ->
        let
          leads = selectedLeadsForActiveStory gameData state
          summaryLines =
            [ "Story Draft: " <> storyName
            , activeAssignmentLine state
            , selectionProgressLine gameData state
            , draftPreviewLine gameData state
            , dimensionChecklistLine leads
            ]
              <> storyBuilderAssignmentLines state storyName leads
        in
          baseHeader <> intercalate "\n" summaryLines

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
              , { label: "evidence", action: ShowEvidenceNotebookAction }
              , { label: "stories", action: ShowStoriesNotebookAction }
              , { label: "close notebook", action: CloseNotebookAction }
              ]
            NotebookPeople ->
              notebookPeopleOptions gameData state
            NotebookPerson _ ->
              [ { label: "back to people", action: BackToNotebookPeopleAction }
              , { label: "close notebook", action: CloseNotebookAction }
              ]
            NotebookEvidence ->
              [ { label: "back", action: BackToNotebookSectionsAction }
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
              inboxOptions =
                if state.location.name == "Player Office" then
                  map
                    (\dailyLead ->
                      { label: "set active assignment: " <> dailyLead.title
                      , action: SetActiveDailyLeadAction dailyLead.id
                      }
                    )
                    (Array.filter (\dailyLead -> not (isDailyLeadExpiredForCurrentShift state dailyLead)) state.emailInbox)
                else
                  []
            in
              gameData.locationOptions state
                <> inboxOptions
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

activeAssignmentLine :: GameState -> String
activeAssignmentLine state =
  case activeDailyLeadRecord state of
    Just dailyLead ->
      "Active assignment: " <> dailyLead.title
        <> " (story: " <> dailyLead.storyName <> ", deadline " <> pad2 dailyLead.deadlineHour <> ":" <> pad2 dailyLead.deadlineMinute <> ")"
    Nothing ->
      "Active assignment: none"

selectionFeedbackReply :: GameData -> String -> GameState -> String
selectionFeedbackReply gameData base state =
  base <> "\n" <> selectionProgressLine gameData state <> "\n" <> draftPreviewLine gameData state

isLowConfidencePublish :: Number -> Number -> Boolean
isLowConfidencePublish truth completeness =
  truth < 0.5 && completeness < 0.5

publishRiskLabel :: Number -> Number -> String
publishRiskLabel truth completeness
  | truth >= 0.8 && completeness >= 0.7 = "low"
  | truth >= 0.6 && completeness >= 0.5 = "medium"
  | otherwise = "high"

formatSignedTenth :: Number -> String
formatSignedTenth value =
  let
    rounded = Int.toNumber (Int.round (value * 10.0)) / 10.0
    sign = if rounded > 0.0 then "+" else ""
  in
    sign <> show rounded

clampTrust :: Number -> Number
clampTrust trust = max 0.0 (min 1.0 trust)

clampCredibility :: Number -> Number
clampCredibility credibility = max 0.0 (min 1.0 credibility)

isAtOrBelowZero :: Number -> Boolean
isAtOrBelowZero value = value <= 1.0e-9

trustFor :: DialogueId -> GameState -> Number
trustFor dialogueId { npcTrust } =
  case Array.find (\entry -> entry.dialogueId == dialogueId) npcTrust of
    Just entry -> entry.trust
    Nothing -> 0.5

setTrust :: DialogueId -> Number -> Array NPCTrust -> Array NPCTrust
setTrust dialogueId trust npcTrust =
  let
    nextEntry = { dialogueId, trust: clampTrust trust }
  in
    case Array.findIndex (\entry -> entry.dialogueId == dialogueId) npcTrust of
      Just index -> Array.updateAt index nextEntry npcTrust # case _ of
        Just updated -> updated
        Nothing -> npcTrust
      Nothing -> npcTrust <> [ nextEntry ]

adjustTrust :: DialogueId -> Number -> GameState -> GameState
adjustTrust dialogueId delta state =
  let
    nextTrust = trustFor dialogueId state + delta
  in
    state { npcTrust = setTrust dialogueId nextTrust state.npcTrust }

addReputationEvent :: DialogueId -> Number -> String -> GameState -> GameState
addReputationEvent dialogueId delta reason state =
  if delta == 0.0 then
    state
  else
    state { reputationEvents = state.reputationEvents <> [ { dialogueId, delta, reason } ] }

adjustTrustWithReason :: DialogueId -> Number -> String -> GameState -> GameState
adjustTrustWithReason dialogueId requestedDelta reason state =
  let
    before = trustFor dialogueId state
    withTrust = adjustTrust dialogueId requestedDelta state
    after = trustFor dialogueId withTrust
  in
    addReputationEvent dialogueId (after - before) reason withTrust

adjustCredibility :: Number -> GameState -> GameState
adjustCredibility delta state =
  state { credibility = clampCredibility (state.credibility + delta) }

adjustAllTrust :: Number -> GameState -> GameState
adjustAllTrust delta state =
  state
    { npcTrust =
        map
          (\entry -> entry { trust = clampTrust (entry.trust + delta) })
          state.npcTrust
    }

addUniqueDialogueId :: DialogueId -> Array DialogueId -> Array DialogueId
addUniqueDialogueId dialogueId dialogueIds =
  if elem dialogueId dialogueIds then dialogueIds else dialogueIds <> [ dialogueId ]

sourceDialogueIds :: Array Lead -> Array DialogueId
sourceDialogueIds leads =
  Array.foldl
    (\acc lead ->
      case lead.sourceDialogueId of
        Just dialogueId -> addUniqueDialogueId dialogueId acc
        Nothing -> acc
    )
    []
    leads

-- | Returns starting patience for an NPC based on current trust level.
startingPatience :: Number -> Int
startingPatience trust
  | trust >= 0.7 = 120
  | trust >= 0.4 = 100
  | otherwise = 80

-- | Returns remaining patience for the given NPC, defaulting to trust-derived starting value.
patienceFor :: DialogueId -> GameState -> Int
patienceFor dialogueId state =
  case Array.find (\entry -> entry.dialogueId == dialogueId) state.npcPatience of
    Just entry -> entry.patience
    Nothing -> startingPatience (trustFor dialogueId state)

setPatienceEntry :: DialogueId -> Int -> Array { dialogueId :: DialogueId, patience :: Int } -> Array { dialogueId :: DialogueId, patience :: Int }
setPatienceEntry dialogueId patience npcPatience =
  let nextEntry = { dialogueId, patience }
  in
    case Array.findIndex (\entry -> entry.dialogueId == dialogueId) npcPatience of
      Just index -> Array.updateAt index nextEntry npcPatience # case _ of
        Just updated -> updated
        Nothing -> npcPatience
      Nothing -> npcPatience <> [ nextEntry ]

-- | Deducts `cost` patience from the given NPC.
depletePatience :: DialogueId -> Int -> GameState -> GameState
depletePatience dialogueId cost state =
  let next = patienceFor dialogueId state - cost
  in state { npcPatience = setPatienceEntry dialogueId next state.npcPatience }

-- | Returns true when the player's trust with the NPC meets the threshold.
trustGate :: DialogueId -> Number -> GameState -> Boolean
trustGate dialogueId minTrust state = trustFor dialogueId state >= minTrust

-- | Returns true when player credibility meets the threshold.
credibilityGate :: Number -> GameState -> Boolean
credibilityGate minCredibility state = state.credibility >= minCredibility

-- | Returns true when the player has discovered the given lead.
leadGate :: LeadId -> GameState -> Boolean
leadGate leadId state = elem leadId state.discoveredLeads

-- | Returns true when the current time of day matches.
timeGate :: TimeOfDay -> GameState -> Boolean
timeGate requiredTime state = state.timeOfDay == requiredTime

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

renderNoticeBoard :: GameState -> String
renderNoticeBoard { noticeBoard } =
  if Array.null noticeBoard then
    "Notice Board\nNo notices posted."
  else
    "Notice Board\n" <> intercalate "\n" (map (\line -> "- " <> line) noticeBoard)

reputationPercent :: DialogueId -> GameState -> Int
reputationPercent dialogueId state =
  Int.round (trustFor dialogueId state * 100.0)

formatSignedReputationDelta :: Number -> String
formatSignedReputationDelta delta =
  let
    points = Int.round (delta * 100.0)
    sign = if points > 0 then "+" else ""
  in
    sign <> show points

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

describeLeadType :: LeadType -> String
describeLeadType leadType =
  case leadType of
    InterviewLead -> "interview"
    ObservationLead -> "observation"
    PhotoLead -> "photo"
    DocumentLead -> "document"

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

hypothesisConfidence :: GameData -> GameState -> HypothesisId -> Number
hypothesisConfidence gameData { discoveredLeads } hypothesisId =
  let
    relatedLeads =
      Array.mapMaybe
        (\leadId -> do
          lead <- gameData.findLead leadId
          if elem hypothesisId lead.relatedTo then Just lead else Nothing
        )
        discoveredLeads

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
            Refutes -> acc + lead.reliability
            _ -> acc
        )
        0.0
        relatedLeads

    denominator = supportSum + refuteSum
  in
    if denominator == 0.0 then
      0.5
    else
      supportSum / denominator

renderStoriesNotebook :: GameData -> GameState -> String
renderStoriesNotebook gameData state =
  let
    discoveredStories = discoveredStorySummaries gameData state
  in
    if Array.null discoveredStories then
      "none"
    else
      intercalate "\n" (map _.summary discoveredStories)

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

        boostOptions =
          case activeDailyLeadForStory storyName state of
            Just _ ->
              Array.mapMaybe
                (\leadId -> do
                  lead <- gameData.findLead leadId
                  if not (elem leadId state.selectedStoryLeads) then
                    Nothing
                  else
                    Just
                      { label:
                          "boost info for selected lead: " <> lead.description
                            <> " (+" <> show (leadBoostFor leadId state) <> " current)"
                      , action: BoostLeadAction leadId 1
                      }
                )
                storyLeadIds
            Nothing ->
              []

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
          <> boostOptions
          <> lockedLeadSlots

renderNotebook :: GameData -> GameState -> String
renderNotebook gameData state =
  "Notebook\n"
    <> "people: " <> renderPeopleNotebook gameData state <> "\n"
    <> "evidence: " <> renderEvidenceNotebook gameData state <> "\n"
    <> "stories: " <> renderStoriesNotebook gameData state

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

activeDailyLeadForStory :: String -> GameState -> Maybe DailyLead
activeDailyLeadForStory storyName state =
  case activeDailyLeadRecord state of
    Just dailyLead | dailyLead.storyName == storyName -> Just dailyLead
    _ -> Nothing

clockMinutes :: GameState -> Int
clockMinutes state = state.currentHour * 60 + state.currentMinute

dailyLeadDeadlineMinutes :: DailyLead -> Int
dailyLeadDeadlineMinutes dailyLead = dailyLead.deadlineHour * 60 + dailyLead.deadlineMinute

isDailyLeadExpiredForCurrentShift :: GameState -> DailyLead -> Boolean
isDailyLeadExpiredForCurrentShift state dailyLead =
  clockMinutes state > dailyLeadDeadlineMinutes dailyLead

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

meetsDailyLeadRequirements :: DailyLead -> GameState -> Array Lead -> Boolean
meetsDailyLeadRequirements dailyLead state leads =
  coveredDimensionCount leads >= dailyLead.minimumDimensions
    && informationScore state leads >= dailyLead.minimumInformationScore

dailyLeadGateReply :: DailyLead -> GameState -> Array Lead -> String
dailyLeadGateReply dailyLead state leads =
  let
    dimensionsCovered = coveredDimensionCount leads
    info = informationScore state leads
    missingDimensions = max 0 (dailyLead.minimumDimensions - dimensionsCovered)
    missingInfo = max 0.0 (dailyLead.minimumInformationScore - info)
  in
    "Daily assignment gate: publication blocked.\n"
      <> "Assignment: " <> dailyLead.title <> "\n"
      <> "Needed dimensions: " <> show dailyLead.minimumDimensions <> " (you have " <> show dimensionsCovered <> ")\n"
      <> "Needed information score: " <> show dailyLead.minimumInformationScore <> " (you have " <> show info <> ")\n"
      <> "Missing: " <> show missingDimensions <> " dimensions and " <> show missingInfo <> " information points."

renderDailyLeadInbox :: GameState -> String
renderDailyLeadInbox state =
  let
    activeLine =
      case activeDailyLeadRecord state of
        Just dailyLead -> "Active: " <> dailyLead.title <> " (deadline " <> pad2 dailyLead.deadlineHour <> ":" <> pad2 dailyLead.deadlineMinute <> ")"
        Nothing -> "Active: none"

    inboxLines =
      map
        (\dailyLead ->
          "- " <> dailyLead.title
            <> " [story: " <> dailyLead.storyName <> "]"
            <> " [deadline " <> pad2 dailyLead.deadlineHour <> ":" <> pad2 dailyLead.deadlineMinute <> "]"
            <> " [min dims " <> show dailyLead.minimumDimensions <> ", min info " <> show dailyLead.minimumInformationScore <> "]"
        )
        state.emailInbox
  in
    "Inbox\n" <> activeLine <> "\n" <> if Array.null inboxLines then "- empty" else intercalate "\n" inboxLines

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
                      isTrue = not lead.falseLead && lead.supportsOrContradicts == Supports
                      verdict = if isTrue then "TRUE!" else "FALSE!"
                      impact = show (Int.round (lead.reliability * 10.0))
                    pure ("- " <> lead.description <> " | " <> verdict <> " " <> (if isTrue then "+" else "-") <> impact)
                  )
                  story.leads
                )
          )
          stories
        )

isPublishedBeforeDeadline :: DailyLead -> PublishedStory -> Boolean
isPublishedBeforeDeadline dailyLead story =
  let
    storyMinutes = story.publishedHour * 60 + story.publishedMinute
    deadlineMinutes = dailyLead.deadlineHour * 60 + dailyLead.deadlineMinute
  in
    storyMinutes <= deadlineMinutes

latestPublishedForStory :: String -> Array PublishedStory -> Maybe PublishedStory
latestPublishedForStory storyName stories =
  Array.find (\story -> story.storyName == Just storyName) (Array.reverse stories)

dailyLeadOutcomeLine :: GameState -> String
dailyLeadOutcomeLine state =
  case activeDailyLeadRecord state of
    Nothing -> "No active assignment was tracked today."
    Just dailyLead ->
      case latestPublishedForStory dailyLead.storyName state.dailyPublishedStories of
        Nothing -> "Assignment missed: " <> dailyLead.title <> " (deadline " <> pad2 dailyLead.deadlineHour <> ":" <> pad2 dailyLead.deadlineMinute <> ")."
        Just story ->
          if isPublishedBeforeDeadline dailyLead story then
            "Assignment completed on time: " <> dailyLead.title <> "."
          else
            "Assignment completed late: " <> dailyLead.title <> "."

dailyLeadCredibilityDelta :: GameState -> Number
dailyLeadCredibilityDelta state =
  case activeDailyLeadRecord state of
    Nothing -> 0.0
    Just dailyLead ->
      case latestPublishedForStory dailyLead.storyName state.dailyPublishedStories of
        Nothing -> -0.1
        Just story ->
          if isPublishedBeforeDeadline dailyLead story then
            0.05
          else
            -0.05

publishStory :: GameData -> GameState -> StepResult
publishStory gameData state =
  let
    leads = selectedLeadsForActiveStory gameData state
    truth = truthScore leads
    coherence = coherenceScore leads
    completeness = completenessScore leads
  in
    if Array.null leads then
      { state
      , reply: "Select at least one lead before publishing."
      }
    else if
      case state.activeStoryId of
        Just storyName ->
          case activeDailyLeadForStory storyName state of
            Just dailyLead -> not (meetsDailyLeadRequirements dailyLead state leads)
            Nothing -> false
        Nothing -> false
      then
        case state.activeStoryId of
          Just storyName ->
            case activeDailyLeadForStory storyName state of
              Just dailyLead ->
                { state
                , reply: dailyLeadGateReply dailyLead state leads
                }
              Nothing ->
                { state
                , reply: "Daily assignment requirements are not met."
                }
          Nothing ->
            { state
            , reply: "Daily assignment requirements are not met."
            }
    else if isLowConfidencePublish truth completeness && not state.publishConfirmPending then
      { state: state { publishConfirmPending = true }
      , reply:
          "This draft looks risky to publish.\n"
            <> "truth: " <> show truth <> "\n"
            <> "coherence: " <> show coherence <> "\n"
            <> "completeness: " <> show completeness <> "\n"
            <> "Choose 'publish anyway' to proceed or 'keep editing' to revise."
      }
    else
      let
        story =
          { storyName: state.activeStoryId
          , leads: map (\lead -> lead.id) leads
          , truth
          , coherence
          , completeness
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
        credibilityDelta = withConsequences.credibility - state.credibility
        withStorageState = withConsequences
          { dailyPublishedStories = state.dailyPublishedStories <> [ story ]
          , storyBuilderOpen = false
          , selectedStoryLeads = []
          , activeStoryId = Nothing
          , publishConfirmPending = false
          , storyDrafts =
              case state.activeStoryId of
                Just storyName -> removeStoryDraft storyName state.storyDrafts
                Nothing -> state.storyDrafts
          , resolvedStories = withResolvedStories
          }
      in
        { state: withStorageState
        , reply:
            "Story published.\n"
              <> "truth: " <> show truth <> "\n"
              <> "coherence: " <> show coherence <> "\n"
              <> "completeness: " <> show completeness <> "\n"
                <> "credibility: " <> show withConsequences.credibility <> " (" <> formatSignedTenth credibilityDelta <> ")\n"
                <> "source trust: " <> formatSignedTenth trustDelta <> (if Array.null sourceIds then " (none)" else " (" <> sourceNames <> ")") <> "\n"
              <> "story status: " <> (if isResolved then "resolved" else "developing") <> "\n"
              <> "risk signal: " <> publishRiskLabel truth completeness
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

        noPublicationDelta = if Array.null state.dailyPublishedStories then -0.1 else 0.0
        assignmentDelta = dailyLeadCredibilityDelta state
        credibilityAfterDay = adjustCredibility (noPublicationDelta + assignmentDelta) state

        afterSleep = credibilityAfterDay
          { timeOfDay = nextTimeOfDay
          , currentHour = if nextTimeOfDay == Day then dayStartHour else dayEndHour
          , currentMinute = if nextTimeOfDay == Day then dayStartMinute else dayEndMinute
          , waitMenuOpen = false
          , insight = min credibilityAfterDay.maxInsight (credibilityAfterDay.insight + 3)
          , coffeeBreaksToday = 0
          , npcPatience = []
          , dailyPublishedStories = []
          , activeDailyLead = Nothing
          , emailInbox = [ defaultDailyLead ]
          , inboxSeededToday = true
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
          (if Array.null state.dailyPublishedStories then
            "No stories were filed today.\n"
          else
            renderDayEndReport gameData state <> "\n")
            <> dailyLeadOutcomeLine state <> "\n"
            <> "Daily publication penalty: " <> formatSignedTenth noPublicationDelta <> "\n"
            <> "Daily assignment result: " <> formatSignedTenth assignmentDelta <> "\n"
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
          if isDailyLeadExpiredForCurrentShift state dailyLead then
            { state
            , reply: "That assignment has expired for this shift."
            }
          else
            { state: state { activeDailyLead = Just dailyLeadId }
            , reply:
                "Active assignment set: " <> dailyLead.title
                  <> " (deadline " <> pad2 dailyLead.deadlineHour <> ":" <> pad2 dailyLead.deadlineMinute <> ")"
            }
        Nothing ->
          { state
          , reply: "That assignment is no longer in your inbox."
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

    ShowEvidenceNotebookAction ->
      { state: state { notebookSection = NotebookEvidence }
      , reply: "Evidence\n" <> renderEvidenceNotebook gameData state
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
