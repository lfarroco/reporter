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
  | DeselectStoryLeadAction LeadId
  | PublishStoryAction
  | ConfirmPublishStoryAction
  | CancelPublishStoryAction
  | CloseStoryBuilderAction
  | EndDialogueAction
  | ViewNotebookAction
  | ShowPeopleNotebookAction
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

type PublishedStory =
  { leads :: Array LeadId
  , truth :: Number
  , coherence :: Number
  , completeness :: Number
  }

type StoryDraft =
  { storyName :: String
  , leadIds :: Array LeadId
  }

type GameState =
  { location :: Location
  , timeOfDay :: TimeOfDay
  , activeDialogue :: Maybe DialogueId
  , activeDialogueNode :: Maybe String
  , notebookOpen :: Boolean
  , notebookSection :: NotebookSection
  , storyBuilderOpen :: Boolean
  , metDialogues :: Array DialogueId
  , npcTrust :: Array NPCTrust
  , discoveredLeads :: Array LeadId
  , selectedStoryLeads :: Array LeadId
  , storyDrafts :: Array StoryDraft
  , inventory :: Array ItemId
  , credibility :: Number
  , insight :: Int
  , maxInsight :: Int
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
  , unlockedLocationSecrets :: Array String
  , investigationSeed :: Int
  , resolvedStories :: Array String
  }

type StepResult =
  { state :: GameState
  , reply :: String
  }

createInitialState :: GameData -> LocationId -> GameState
createInitialState gameData startLocationId =
  { location: resolveLocation gameData startLocationId
  , timeOfDay: Day
  , activeDialogue: Nothing
  , activeDialogueNode: Nothing
  , notebookOpen: false
  , notebookSection: NotebookSections
  , storyBuilderOpen: false
  , metDialogues: []
  , npcTrust: []
  , discoveredLeads: []
  , selectedStoryLeads: []
  , storyDrafts: []
  , inventory: []
  , credibility: 0.8
  , insight: 3
  , maxInsight: 5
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
  , unlockedLocationSecrets: []
  , investigationSeed: 17
  , resolvedStories: []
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

mysterySmellStoryName :: String
mysterySmellStoryName = "Mystery Smell"

marinaSmugglingStoryName :: String
marinaSmugglingStoryName = "Marina Smuggling"

gnomeTheftStoryName :: String
gnomeTheftStoryName = "Gnome Theft"

isMysterySmellResolved :: GameState -> Boolean
isMysterySmellResolved state = elem mysterySmellStoryName state.resolvedStories

isMarinaSmugglingResolved :: GameState -> Boolean
isMarinaSmugglingResolved state = elem marinaSmugglingStoryName state.resolvedStories

isGnomeTheftResolved :: GameState -> Boolean
isGnomeTheftResolved state = elem gnomeTheftStoryName state.resolvedStories

locationDescription :: GameState -> String
locationDescription state@{ location, timeOfDay } =
  case location.id, isMysterySmellResolved state, isMarinaSmugglingResolved state, isGnomeTheftResolved state of
    LocationId "town-square", true, _, _ ->
      case timeOfDay of
        Day -> "The square is busy enough to hide a rumor in plain sight. The public notice board faces the crossroads between the marina, town hall, and your office. The air smells cleaner now that the source has been dealt with. Sal's Diner sits on the corner, and the path to Memorial Park winds off to the right."
        Night -> "The square empties out after dark. The notice board creaks in the wind, and the streetlamp throws long shadows across the bench. For once, the night air is clear."

    LocationId "park", true, _, true ->
      case timeOfDay of
        Day -> "A modest park with a gazebo, two benches, and a neatly restored row of garden gnomes. Their pedestals now have fresh bolts and hand-painted nameplates. The air is finally clean, and the park feels like itself again."
        Night -> "The park is quiet under the streetlight. The recovered gnomes stand watch from their pedestals, and the sewer vent no longer floods the path with odor."

    LocationId "park", true, _, false ->
      case timeOfDay of
        Day -> "A modest park with a gazebo, two benches, and a row of pedestals where garden gnomes once stood in cheerful formation. Three pedestals are conspicuously empty. The air is finally fresh instead of sour."
        Night -> "The park is still and dark. The empty gnome pedestals cast eerie little shadows under the streetlight. The sewer vent is quiet now, and the worst of the odor is gone."

    LocationId "park", false, _, true ->
      case timeOfDay of
        Day -> "A modest park with a gazebo, two benches, and a restored row of garden gnomes. Their return has become local legend, even if a faint odor still drifts in from Town Square."
        Night -> "The park is still and dark, but the gnomes are back in place. The sewer vent nearby still gurgles now and then, carrying a stubborn trace of odor."

    LocationId "diner", true, _, _ ->
      case timeOfDay of
        Day -> "The diner still smells like burnt coffee, but the greasy stench that used to leak into the square has eased. A handwritten sign reads 'VOTED BEST EGGS 1987.' The once-hidden health inspection certificate now hangs in plain sight."
        Night -> "The diner is closed, but the neon 'OPEN' sign still flickers uncertainly. The heavy odor that used to cling to the doorway is mostly gone."

    LocationId "marina", _, true, _ ->
      case timeOfDay of
        Day -> "The marina smells like salt and diesel, but now every crate movement runs through visible checkpoint logs. Workers move with less tension, and no one pretends after-hours traffic is routine anymore."
        Night -> "The marina is quieter at night than it used to be. Floodlights cover the fence line, and tagged manifests hang from the gate office for every late shipment."

    LocationId "marina-warehouse", _, true, _ ->
      case timeOfDay of
        Day -> "Inside the warehouse, crates now carry clear identifiers and inspection tags. The hurried signs of concealment are gone."
        Night -> "The warehouse is dim but orderly. Long shadows stretch under the security lights, broken by bright audit tags on stacked crates."

    LocationId "mayor-office", _, true, _ ->
      case timeOfDay of
        Day -> "Town Hall is still polished and formal, but new compliance memos and public disclosure notices are posted where everyone can see them."
        Night -> "Town Hall is dark for the night. Through the window you can still make out the posted transparency notices on the lobby board."

    _, _, _, _ ->
      case timeOfDay of
        Day -> location.dayDescription
        Night -> location.nightDescription

describeLocation :: GameData -> GameState -> String
describeLocation gameData state@{ location, timeOfDay, activeDialogue, notebookOpen } =
  case activeDialogue, notebookOpen of
    Just dialogueId, _ ->
      "You are talking to the " <> gameData.describeDialogue dialogueId <> " in the " <> String.toLower location.name <> "."

    Nothing, true ->
      "You are reading your notebook in the " <> String.toLower location.name <> "."

    Nothing, false ->
      "Time: " <> describeTimeOfDay timeOfDay <> "\n"
        <> "Location: " <> location.name <> "\n"
        <> locationDescription state

canMoveTo :: LocationId -> GameState -> Boolean
canMoveTo destination { location } = elem destination location.connectsTo

currentOptions :: GameData -> GameState -> Array PlayerOption
currentOptions gameData state@{ activeDialogue, notebookOpen, notebookSection, storyBuilderOpen, locationPeopleOpen, gameOver, victoryAchieved } =
  map (displayOption state) rawOptions
  where
  rawOptions =
    if gameOver || victoryAchieved then
      []
    else
      case activeDialogue, notebookOpen, storyBuilderOpen of
        Just dialogueId, _, _ ->
          gameData.dialogueOptions state dialogueId

        Nothing, true, _ ->
          case notebookSection of
            NotebookSections ->
              [ { label: "people", action: ShowPeopleNotebookAction }
              , { label: "evidence", action: ShowEvidenceNotebookAction }
              , { label: "stories", action: ShowStoriesNotebookAction }
              , { label: "close notebook", action: CloseNotebookAction }
              ]
            NotebookPeople ->
              [ { label: "back", action: BackToNotebookSectionsAction }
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
          if locationPeopleOpen then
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

    withTrust = Array.foldl (\nextState dialogueId -> adjustTrust dialogueId trustDelta nextState) state sourceIds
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

renderPeopleNotebook :: GameData -> GameState -> String
renderPeopleNotebook gameData { metDialogues } =
  if Array.null metDialogues then
    "none"
  else
    intercalate " | " (map gameData.notebookEntryForDialogue metDialogues)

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
    intercalate " | "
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
                story.name <> ": "
                  <> intercalate " | "
                      (Array.mapMaybe
                        (\leadId -> do
                          lead <- gameData.findLead leadId
                          pure lead.description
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
storyBuilderOptions gameData { discoveredLeads, selectedStoryLeads, activeStoryId, publishConfirmPending } =
  case activeStoryId of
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
              if not (elem leadId discoveredLeads) then Nothing
              else if elem leadId selectedStoryLeads then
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
                , discovered: elem leadId discoveredLeads
                }
              )
              storyLeadIds
            )

        publishOptions =
          if publishConfirmPending then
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
      Just lead -> baseReply <> "\nNew lead discovered: " <> lead.description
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
        story = { leads: map (\lead -> lead.id) leads, truth, coherence, completeness }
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
  case action of
    MoveToAction destination ->
      if canMoveTo destination state then
        let
          destinationLocation = resolveLocation gameData destination
        in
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

        afterSleep = state
          { timeOfDay = nextTimeOfDay
          , insight = min state.maxInsight (state.insight + 3)
          , npcPatience = []
          , dailyPublishedStories = []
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
      { state: state { activeDialogueNode = Just nodeId }
      , reply: speechLine line
      }

    ClearDialogueNodeAction line ->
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
          { state
          , reply: speechLine line
          }
      else if state.insight >= cost then
        let
          nextAskedQuestions = case selectedLabel of
            Just label -> addAskedInsightQuestion (insightQuestionKey state label) state.askedInsightQuestions
            Nothing -> state.askedInsightQuestions
        in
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
          { state: nextState { activeDialogue = Nothing, activeDialogueNode = Nothing }
          , reply: speechLine line <> "\nThey've had enough questions for now."
          }
        else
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
              in
                { state: discovered.state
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
      { state
      , reply: speechLine line
      }

    SpeakAndDiscoverLeadAction line leadId ->
      discoverLead gameData leadId (speechLine line) state

    SpeakAndGainItemAction line itemId ->
      gainItem gameData itemId (speechLine line) state

    SpeakAndAdjustTrustAction dialogueId delta line ->
      { state: adjustTrust dialogueId delta state
      , reply: speechLine line
      }

    SpeakAdjustTrustAndGainItemAction dialogueId delta line itemId ->
      let
        nextState = adjustTrust dialogueId delta state
      in
        gainItem gameData itemId (speechLine line) nextState

    SpeakAdjustTrustAndDiscoverLeadAction dialogueId delta line leadId ->
      let
        nextState = adjustTrust dialogueId delta state
      in
        discoverLead gameData leadId (speechLine line) nextState

    UseCameraAction line leadId ->
      discoverLead gameData leadId line state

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
      publishStory gameData state

    ConfirmPublishStoryAction ->
      publishStory gameData (state { publishConfirmPending = true })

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
      { state: state { activeDialogue = Nothing, activeDialogueNode = Nothing }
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
