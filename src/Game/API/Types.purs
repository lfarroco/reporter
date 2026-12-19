module Game.API.Types where

import Prelude

import Data.Maybe (Maybe)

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

instance showSupport :: Show Support where
  show Supports = "Supports"
  show Refutes = "Refutes"
  show Neutral = "Neutral"

data Sentiment
  = Likes
  | Dislikes

type Reaction =
  { name :: String
  , sentiment :: Sentiment
  }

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
  , restricted :: Boolean
  , source :: String
  , sourceDialogueId :: Maybe DialogueId
  , dimensions :: Array StoryDimension
  , supportsOrContradicts :: Support
  , reactions :: Array Reaction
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
  | ShowStoriesNotebookAction
  | OpenNotebookStoryAction String
  | BackToNotebookSectionsAction
  | BackToNotebookStoriesAction
  | CloseNotebookAction
  | SpendIPAndSpeakAction Int String
  | SpendIPAndDiscoverLeadAction Int String LeadId
  | SpendPatienceAndSpeakAction DialogueId Int String
  | OpenLocationPeopleAction
  | CloseLocationPeopleAction
  | InvestigateLocationAction

data NotebookSection
  = NotebookSections
  | NotebookPeople
  | NotebookPerson DialogueId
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

type StoryOutcome =
  { id :: String
  , specificLeads :: Array Lead
  }

type StoryInfo =
  { name :: String
  , leadIds :: Array LeadId
  , outcomes :: Array StoryOutcome
  }

type GameData =
  { findLocation :: LocationId -> Maybe Location
  , findLead :: LeadId -> Maybe Lead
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
  , activeStoryOutcomes :: Array { storyName :: String, outcomeId :: String }
  }

type StepResult =
  { state :: GameState
  , reply :: String
  }
