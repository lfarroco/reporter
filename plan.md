# Local Reporter — Implementation Plan (Text Mode)

## Current State

The project is a PureScript app with a clean API/CLI separation:

- **Game.API** — Pure game logic: locations, dialogues, movement, notebook, option selection
- **Game.Data** — Content: 2 placeholder locations (House, Main Street), 2 placeholder NPCs (Dog, Resident)
- **Main** — CLI loop: print state → read input → apply action → repeat
- **CLI.Input** — Synchronous stdin reader (Node.js FFI)
- **Tests** — Spec-based tests covering movement, dialogue, notebook

The architecture already follows the "API server + client" pattern: `Game.API` is stateless and pure (takes `GameData + GameState`, returns `StepResult`). The CLI in `Main.purs` is just one consumer. This is a solid foundation.

---

## Architecture Principle

All game logic lives in `Game.API` as pure functions. The CLI is a thin client that:
1. Sends a player choice (Int or command) to the API
2. Receives a new `GameState` + text reply
3. Renders the reply to the terminal

This means every feature below is implemented in the API layer first, then surfaced in the CLI. When a graphical client replaces the CLI later, nothing in `Game.API` or `Game.Data` changes.

---

## Phases

### Phase 1 — World & Time Foundation

Replace placeholder content with the real game world. Establish the time system.

**1.1 Define the 4 locations** `[completed]`
- Replace House/Main Street with: `PlayerOffice`, `Marina`, `TownSquare`, `MayorOffice`
- Set up `connectsTo` links matching the world map:
  ```
  Marina <-> TownSquare <-> PlayerOffice
  MayorOffice <-> TownSquare
  ```
- Each location gets a short description for text mode
- Update `findLocation` and `locationOptions` in `Game.Data`

**1.2 Add Day/Night time system** `[completed]`
- Add `timeOfDay :: TimeOfDay` (either `Day` or `Night`) to `GameState`
- Add a `SleepAction` that toggles Day ↔ Night (only available in Player's Office bed)
- Location descriptions change based on time (e.g., Marina at night mentions the fence and shadows)
- Update `describeLocation` to incorporate time

**1.3 Update tests** `[completed]`
- Rewrite existing tests against the new locations
- Add tests for time toggle
- Add tests for location connectivity

---

### Phase 2 — NPCs & Schedules

**2.1 Define NPCs** `[completed]`
- Create an `NPC` type: `{ id, name, description, trust :: Number }`
- Define 3 NPCs: Dock Worker, Mayor, Receptionist (optional stretch)
- Each NPC has a schedule: `Array { timeOfDay :: TimeOfDay, locationId :: LocationId }`

**2.2 Schedule-based NPC availability** `[completed]`
- `locationOptions` now checks current `timeOfDay` to determine which NPCs are present
- "talk to Dock Worker" only appears at Marina during Day
- Mayor appears at: Office (Day morning equivalent) / Marina (Day afternoon equivalent → simplify to Day) / inaccessible (Night)
- Dock Worker: Marina (Day) / TownSquare or unavailable (Night)

**2.3 NPC dialogue trees** `[completed]`
- Replace dog/resident dialogues with Dock Worker and Mayor dialogues
- Dock Worker dialogue: topics about the marina, noise, crates, can eventually give Rusty Key
- Mayor dialogue: topics about town business, the marina inspection, defensive about ledger
- Dialogues should reveal facts (see Phase 3)

**2.4 NPC Trust** `[completed]`
- Add `trust :: Number` per NPC to `GameState` (start at 0.5)
- Trust determines which dialogue options are available (e.g., Dock Worker only gives key at trust ≥ 0.7)
- Trust changes on publish (Phase 5)

**2.5 Tests** `[completed]`
- NPC appears at correct location/time
- NPC dialogue options match trust level
- Schedule changes with Day/Night

---

### Phase 3 — Facts & Evidence

**3.1 Define the Fact system** `[completed]`
- Create a `Fact` type:
  ```
  { id :: FactId
  , description :: String
  , factType :: FactType  -- Interview | Observation | Photo | Document
  , reliability :: Number  -- 0.0 to 1.0
  , restricted :: Boolean
  , source :: String  -- NPC name or location
  , relatedTo :: Array HypothesisId
  , supportsOrRefutes :: Support  -- Supports | Refutes | Neutral
  }
  ```
- Define 8–12 hardcoded facts for "The Marina Mystery"
- Include 1–2 false leads (e.g., a rumor from the Diner or a misleading NPC statement)

**3.2 Fact discovery actions** `[completed]`
- New action: `DiscoverFactAction FactId` — triggered by dialogue choices, observation, camera use
- Discovered facts are stored in `GameState` as `discoveredFacts :: Array FactId`
- A fact can only be discovered once
- CLI shows "New fact discovered: ..." when a fact is found

**3.3 Items system** `[completed]`
- Add `inventory :: Array ItemId` to `GameState`
- 3 items: `Camera`, `RustyKey`, `PressPass`
- Camera: starts in inventory (found in Office desk at game start)
- RustyKey: given by Dock Worker when trust is high enough
- PressPass: starts in inventory (you're a journalist)

**3.4 Item-gated access** `[completed]`
- `RustyKey` unlocks Marina Warehouse (new sub-area or a special option at Marina)
- `PressPass` unlocks Mayor's inner office
- `Camera` enables `UseCameraAction` at certain locations/times → generates photo facts

**3.5 Camera mechanics** `[completed for marina fence photo flow]`
- `UseCameraAction` available at specific locations (Marina fence at Night, Mayor's ledger, Town Square bench)
- Produces a photo fact with high reliability (0.9)
- Some photos are "restricted" — if an NPC is present and witnesses it, trust decreases
- Add camera to location options where photo opportunities exist

**3.6 Tests** `[completed for fact discovery, items, and camera]`
- Fact discovery adds to state
- Duplicate discovery is ignored
- Item-gated areas only accessible with item
- Camera produces correct fact type

---

### Phase 4 — Notebook & Hypothesis System

**4.1 Notebook overhaul** `[in progress]`
- Three tabs (already stubbed): **Theories**, **People**, **Evidence**
- **People**: List of met NPCs with notebook entries (already partially working)
- **Evidence**: List of discovered facts, grouped by type (interviews, photos, documents)
- **Theories**: List of hypotheses with current confidence

**4.2 Hypothesis system** `[completed]`
- Create a `Hypothesis` type:
  ```
  { id :: HypothesisId
  , description :: String
  , confidence :: Number  -- 0.0 to 1.0, derived from supporting facts
  }
  ```
- Define 2–3 hypotheses for the Marina Mystery:
  - "The Mayor is smuggling goods through the marina"
  - "The Dock Worker is running an unauthorized side operation"
  - "The noise was just routine maintenance"
- Confidence auto-updates when new facts are discovered based on how many supporting/refuting facts exist

**4.3 Confidence calculation** `[completed]`
- Each fact has `relatedTo` and `supportsOrRefutes` fields
- Confidence = (supporting facts' reliability sum) / (supporting + refuting reliability sum)
- Default confidence when no facts: 0.5
- Player sees confidence shift in the Theories tab

**4.4 Tests** `[completed for hypothesis confidence and notebook stories tab]`
- Notebook renders all three tabs
- Hypothesis confidence changes with fact discovery
- Evidence tab groups by type

---

### Phase 5 — Story Builder & Publishing

**5.1 Story Builder** `[completed]`
- New action: `OpenStoryBuilderAction` (available at Office desk/typewriter)
- Player enters a "compose" mode showing all discovered facts
- Player selects 2–4 facts to include in their story
- New actions: `SelectFactAction FactId`, `DeselectFactAction FactId`, `PublishStoryAction`

**5.2 Story evaluation** `[completed for core scores]`
- **Truth Score**: Average reliability of selected facts. If a false-lead fact is included, its "true reliability" is 0.0 regardless of displayed reliability
- **Coherence Score**: Do selected facts relate to the same hypothesis? Score based on overlap of `relatedTo` fields
- **Completeness Score**: Does the story cover Who/What/When/Where/How? Each fact contributes to one or more of the 5W categories. Score = covered categories / 5

**5.3 Publish consequences** `[completed]`
- Display the evaluation scores to the player
- Adjust NPC trust:
  - If story is truthful → NPCs who were sources gain trust
  - If story is false → NPCs who know the truth lose trust
- Adjust credibility (see Phase 6)

**5.4 Tests** `[completed for builder flow and score calculation]`
- Story builder shows only discovered facts
- Selecting/deselecting facts works
- Truth, coherence, completeness scores calculate correctly
- Edge cases: 0 facts selected, all false leads, etc.

---

### Phase 6 — Credibility, Retractions & Win/Lose

**6.1 Credibility meter** `[completed]`
- Add `credibility :: Number` to `GameState`, starts at 0.8
- Displayed in the CLI status line
- Credibility changes after each publish:
  - `truth_score >= 0.7` → credibility += 0.1 (capped at 1.0)
  - `truth_score < 0.5` → triggers retraction

**6.2 Retraction system** `[completed for core next-sleep retraction cycle]`
**6.2 End-of-day report system** `[completed - replaced retraction system]`
- Removed asynchronous retraction penalties that occurred on next sleep
- Replaced with immediate synchronous end-of-day report displayed when sleeping
- Report shows all stories published that day with:
  - Story number ("— Story 1")
  - Each fact from the story listing:
    - Fact description
    - Verdict (TRUE! or FALSE!) based on primary hypothesis support
    - Reputation impact (+/- points, calculated from fact.reliability * 10)
  - All stories cleared from `dailyPublishedStories` after sleep
- This gives immediate feedback on story accuracy without delays or asynchronous penalties
- NPC trust no longer changes post-publish (trust only changes on publish event itself via `applyPublishConsequences`)
- Credibility changes persist, no retraction-triggered reversals

**6.3 Win/Lose conditions** `[completed]`
- **Game Over**: `credibility <= 0.0` → "You've been fired. Game Over."
- **Win**: Player publishes a story with `truth_score >= 0.9` AND `completeness >= 0.8` → "Your story breaks the case wide open. Career advances!"
- Both conditions checked after publish + sleep cycle

**6.4 Notice Board** `[completed for lead + retraction posting/read flow]`
**6.4 Notice Board** `[completed for lead + story posting/read flow]`
- Town Square gets a "read notice board" option
- Shows: initial lead ("Noise complaint at the marina last night"), published story summaries
- Gives the player a sense of the public narrative
- Note: Retraction posting removed as retraction system was replaced with end-of-day report

**6.5 Tests** `[completed]`
- Credibility adjusts correctly
- Game over at credibility 0
- Win condition met with high truth + completeness
- Notice board updates after publish
- End-of-day report displays facts with TRUE!/FALSE! verdicts on sleep

---

### Phase 7 — Content & Balancing

**7.1 "The Marina Mystery" full content**
- Write all dialogue trees for Dock Worker and Mayor
- Define all 8–12 facts with proper reliability scores, types, and hypothesis links
- Ensure there's a clear "ground truth" that the player can uncover
- Plant 1–2 false leads that are tempting to publish
- Ensure multiple valid paths to the truth (talk-heavy, photo-heavy, document-heavy)

**7.2 Expanded world content** `[completed]`
- Added 2 new locations: Sal's Diner (connected to Town Square), Memorial Park (connected to Town Square)
- Added 3 new NPCs: Sal (diner owner, Day at Diner), Mabel (elderly resident, Day at Park / Night at Town Square), Timmy (kid reporter, Day at Town Square / Night at Park)
- Added 2 new storylines with hypotheses:
  - "The Mystery Smell" — mysterious odor plaguing Town Square; two competing hypotheses (Sal's Diner vs old sewer system)
  - "The Great Gnome Heist" — garden gnomes disappearing from Memorial Park
- Added 9 new facts across both storylines (5 smell-related, 4 gnome-related) including false leads
- Each new NPC has branching dialogue trees with trust-gated options, IP pressure branches, and humorous writing
- Park location includes environmental observation actions (examine pedestals, wheelbarrow tracks, sewer vent, photograph gnomes)
- Notice board updated with leads for all three storylines

**7.2 Playtesting in text mode**
- Run through the game manually via CLI
- Verify all paths lead to either win or game-over
- Check that no dead-ends exist (player always has something to do)
- Tune reliability scores so that truth/coherence/completeness feel fair
- Verify NPC trust gates aren't too punishing or too easy

**7.3 Edge cases**
- Publishing with no facts
- Sleeping repeatedly without doing anything
- Trying to use camera where no opportunity exists
- Entering restricted areas without the right item

---

### Phase 8 — Design Amendment v3.1: Resource & Dialogue System

This phase incorporates the v3.1 design amendment for daily resource pressure and deeper dialogue control.

**8.1 Insight Points (IP) system** `[completed]`
- Add `insight :: Int` to `GameState`
- Add `maxInsight :: Int` to `GameState`
- Initialize at day start: `insight = 3`, `maxInsight = 5`
- On sleep, refresh `insight` back to the daily baseline (3), capped by `maxInsight`
- Add dialogue action variants that can spend IP, with visible option labels such as `[Cost: 1 IP]`
- If insufficient IP, action should fail deterministically with: "You don't feel you have enough leverage to ask that right now."
- Add optional "major fact" metadata so discovering high-impact facts can restore `+1` IP immediately (capped)

**8.2 NPC Patience (hidden annoyance meter)** `[completed]`
- Add per-NPC patience tracking to `GameState`, keyed by `DialogueId`
- Base values should derive from trust:
  - high trust starts around 120
  - low trust starts around 80
  - normal starts around 100
- Depletion rules:
  - free questions: -10
  - IP-spending pressure questions: -20
  - accusations: -30
  - empathetic/flattering: 0 (or +5 where authored)
- Telegraphed tone bands:
  - >60 normal
  - 30-60 warning
  - <30 final warning / forced exit behavior
- Forced exit behavior at 0 patience:
  - end dialogue
  - optional trust penalty
  - deterministic message for tests
- On sleep, reset all NPC patience for the new day

**8.3 Dialogue gating by trust, credibility, facts, and context** `[completed]`
- Add utility gating helpers in `Game.API` (or data helpers) for:
  - `trust >= threshold`
  - `credibility >= threshold`
  - `has discovered fact X`
  - `time/location match`
- Support two UX patterns per option:
  - hidden when unmet
  - visible but locked with hint text
- Apply to at least one branch in each major NPC tree to demonstrate capability

**8.4 Updated daily loop behavior** `[completed]`
- Make the day planning pressure explicit in text mode status:
  - current insight
  - current credibility
- Ensure sleep cycle resets both:
  - Insight (daily refresh)
  - NPC patience (daily reset)
- Keep all resets deterministic and testable through API-only transitions

**8.5 Tests for resources and dialogue pressure** `[completed]`
- Add focused system tests in `test/Main.purs` using fake fixture data:
  - IP spending reduces insight by expected amounts
  - insufficient IP blocks paid options with expected message
  - sleep restores daily insight
  - major fact discovery restores +1 IP (if enabled)
  - patience depletes per question type
  - forced dialogue end when patience reaches zero
  - patience resets after sleep
  - trust/credibility/fact/time gates hide or lock as expected

#### Phase 8 Task Checklist

- [ ] Add `insight` and `maxInsight` fields plus reset helpers in `Game.API`
- [ ] Add IP-aware dialogue actions in `OptionAction`
- [ ] Add NPC patience state model and update helpers
- [ ] Add patience depletion routing in dialogue actions
- [ ] Add forced-end behavior for exhausted patience
- [ ] Add gating helper functions (trust/credibility/fact/time/location)
- [ ] Update Dock Worker dialogue to include at least one paid pressure branch
- [ ] Update Mayor dialogue to include at least one credibility-gated branch
- [ ] Add deterministic feedback text for locked/failed asks
- [ ] Add/expand tests in `test/Main.purs` for all new transitions
- [ ] Run `npm test --silent`
- [ ] Update this plan section statuses to completed slices

---

### Phase 9 — Story-Centric Architecture Refactor

Move storyline content out of character files and into per-story files so each storyline is self-contained and easy to author, edit, or remove without touching unrelated code.

**9.1 Define StoryContribution types** `[completed]`
- Add a `StoryContribution` type to `Game.Data.Types` (or a new `Game.Data.Story.Types`):
  ```
  type DialogueContribution =
    { dialogueId :: DialogueId
    , node :: Maybe String        -- Nothing = root options, Just "node-name" = specific branch
    , options :: GameState -> Array PlayerOption
    }

  type LocationContribution =
    { locationId :: LocationId
    , options :: GameState -> Array PlayerOption
    }

  type StoryContribution =
    { hypotheses :: Array Hypothesis
    , facts :: Array Fact
    , dialogueContributions :: Array DialogueContribution
    , locationContributions :: Array LocationContribution
    , noticeboardLeads :: Array String
    }
  ```
- These types form the contract between story files and the compositor

**9.2 Slim down character files to base personality** `[completed]`
- Each character file keeps: dialogue record (id, name, greeting, notebookEntry), schedule, and root-level options only (show press creds, generic questions, leave)
- Storyline-specific dialogue branches and fact-discovery actions move out in 9.4
- Root options should include a generic hook per attached branch (e.g., `SetDialogueNodeAction "sal-kitchen"`) but the content behind that node lives in the story file

**9.3 Slim down location files to base navigation** `[completed]`
- Each location file keeps: location record and base movement/navigation options
- Storyline-specific observation actions (e.g., sewer vent, wheelbarrow tracks, camera opportunities) move out in 9.4
- `Locations.purs` routing keeps the same signature but base options come from location files and story options come from the compositor

**9.4 Migrate storylines into per-story files** `[completed]`
- Create `src/Game/Data/Stories/` directory
- Create one file per storyline:
  - `MarinaSmuggling.purs` — marina smuggling hypotheses, 7 facts, dock worker dialogue branches (marina ops, mayor involvement), mayor dialogue branches (marina, records), marina night camera action
  - `MysterySmell.purs` — smell hypotheses, 5 facts, Sal kitchen dialogue branch, Mabel smell dialogue branch, Timmy smell tip, park sewer vent observation
  - `GnomeTheft.purs` — gnome hypothesis, 4 facts, Mabel gnome dialogue branch, Timmy gnome dialogue branch, park pedestal/wheelbarrow/photo actions
- Each file exports a single `StoryContribution` record
- Hypotheses and facts move from `Hypotheses.purs` / `Facts.purs` into the story files that own them

**9.5 Build the compositor** `[completed]`
- Create `src/Game/Data/Stories.purs` (or expand `Game.Data`) with:
  - `allStories :: Array StoryContribution` — registry of all story files
  - `compositeDialogueOptions :: GameState -> DialogueId -> Array PlayerOption` — merges base character options with matching story dialogue contributions
  - `compositeLocationOptions :: GameState -> Array PlayerOption` — merges base location options with matching story location contributions
  - `allFacts :: Array Fact` and `allHypotheses :: Array Hypothesis` — collected from story records
  - `compositeFindFact :: FactId -> Maybe Fact` — looks up across all stories
- `Game.Data.gameData` switches to use the compositor functions

**9.6 Migrate Hypotheses.purs and Facts.purs to thin aggregators** `[completed]`
- `Hypotheses.purs` becomes: `hypotheses = allStories >>= _.hypotheses`
- `Facts.purs` becomes: `findFact` delegates to `compositeFindFact`
- Or remove these files entirely and let `Game.Data` use the compositor directly

**9.7 Tests for compositor** `[completed]`
- Verify that story contributions merge correctly with base options
- Verify that dialogue nodes from different stories don't collide
- Verify that fact/hypothesis lookup works across all stories
- Verify existing tests still pass (no behavior change, only restructure)
- Run `npm test --silent`

**9.8 Update AGENTS.md and conventions** `[completed]`
- Document the story-per-file convention
- Update Repository Map section
- Add guidance: "To add a new storyline, create a file in `Stories/`, export a `StoryContribution`, register it in `allStories`"

#### Phase 9 Task Checklist

- [x] Define `StoryContribution`, `DialogueContribution`, `LocationContribution` types
- [x] Extract base personality options in each character file
- [x] Extract base navigation options in each location file
- [x] Create `Stories/MarinaSmuggling.purs`
- [x] Create `Stories/MysterySmell.purs`
- [x] Create `Stories/GnomeTheft.purs`
- [x] Build compositor in `Stories.purs`
- [x] Wire `Game.Data.gameData` to compositor
- [x] Simplify `Facts.purs` and `Hypotheses.purs` to aggregators
- [x] Verify all existing tests pass
- [x] Add compositor-specific tests
- [x] Update `AGENTS.md`

---

## Implementation Order Summary

| Step | What                                      | Key Files                                 |
|------|-------------------------------------------|-------------------------------------------|
| 1.1  | 4 real locations + connectivity           | `Game.Data`                               |
| 1.2  | Day/Night time system                     | `Game.API`, `Game.Data`                   |
| 1.3  | Tests for world + time                    | `test/Main.purs`                          |
| 2.1  | NPC type + 3 NPCs                         | `Game.API`, `Game.Data`                   |
| 2.2  | Schedule-based availability               | `Game.Data`                               |
| 2.3  | Dialogue trees                            | `Game.Data`                               |
| 2.4  | NPC trust                                 | `Game.API`                                |
| 2.5  | Tests for NPCs                            | `test/Main.purs`                          |
| 3.1  | Fact type + 8–12 facts                    | `Game.API`, `Game.Data`                   |
| 3.2  | Fact discovery action                     | `Game.API`                                |
| 3.3  | Items in inventory                        | `Game.API`, `Game.Data`                   |
| 3.4  | Item-gated access                         | `Game.Data`                               |
| 3.5  | Camera mechanics                          | `Game.API`, `Game.Data`                   |
| 3.6  | Tests for facts + items                   | `test/Main.purs`                          |
| 4.1  | Notebook 3-tab overhaul                   | `Game.API`                                |
| 4.2  | Hypothesis type + data                    | `Game.API`, `Game.Data`                   |
| 4.3  | Confidence calculation                    | `Game.API`                                |
| 4.4  | Tests for notebook + hypotheses           | `test/Main.purs`                          |
| 5.1  | Story builder mode                        | `Game.API`                                |
| 5.2  | Evaluation (truth/coherence/completeness) | `Game.API`                                |
| 5.3  | Publish consequences                      | `Game.API`                                |
| 5.4  | Tests for story builder                   | `test/Main.purs`                          |
| 6.1  | Credibility meter                         | `Game.API`                                |
| 6.2  | Retraction system                         | `Game.API`, `Game.Data`                   |
| 6.3  | Win/lose conditions                       | `Game.API`                                |
| 6.4  | Notice board                              | `Game.Data`                               |
| 6.5  | Tests for credibility + endgame           | `test/Main.purs`                          |
| 7.1  | Full Marina Mystery content               | `Game.Data`                               |
| 7.2  | Playtesting + tuning                      | —                                         |
| 7.3  | Edge case handling                        | `Game.API`                                |
| 8.1  | Insight Points system                     | `Game.API`, `Game.Data`                   |
| 8.2  | NPC Patience system                       | `Game.API`, `Game.Data`                   |
| 8.3  | Dialogue gating by reputation and trust   | `Game.API`, `Game.Data`                   |
| 8.4  | Daily loop resource reset behavior        | `Game.API`, `Main`                        |
| 8.5  | Tests for resources and dialogue pressure | `test/Main.purs`                          |
| 9.1  | StoryContribution types                   | `Game.Data.Types`                         |
| 9.2  | Slim character files to base personality  | `Game.Data.Characters/*`                  |
| 9.3  | Slim location files to base navigation    | `Game.Data.Locations/*`                   |
| 9.4  | Story-per-file migration                  | `Game.Data.Stories/*`                     |
| 9.5  | Compositor                                | `Game.Data.Stories`                       |
| 9.6  | Facts/Hypotheses become thin aggregators  | `Game.Data.Facts`, `Game.Data.Hypotheses` |
| 9.7  | Compositor tests                          | `test/Main.purs`                          |
| 9.8  | Update AGENTS.md and conventions          | `AGENTS.md`                               |

---

## Notes

- **No new files needed until Phase 3** — most work is expanding `Game.API` and `Game.Data`
- Consider splitting `Game.Data` into `Game.Data.Locations`, `Game.Data.NPCs`, `Game.Data.Facts` once it grows
- The CLI (`Main.purs`) needs minimal changes — it already reads options and displays replies. New game modes (notebook tabs, story builder) are handled via `OptionAction` variants
- `GameData` record acts as the "server config" — all content is injected through it, keeping `Game.API` content-agnostic
- Tests should be written alongside each phase, not deferred

---

## Separation Audit — Story Data vs Core API vs CLI

Audit date: 2026-04-21

### Boundary Status

- Story definitions are mostly well-separated into `src/Game/Data/Stories/*` and composed by `src/Game/Data/Stories.purs`.
- CLI browsing/rendering is mostly thin in `src/Main.purs` (status line, location text, options list, input loop).
- Core API is pure and reusable, but currently contains story-specific location closure prose and story-name branching logic in `locationDescription`, which is a data-layer concern.

### Required Follow-up (Separation Hardening)

#### Phase 10 — Architecture Boundary Hardening

**10.1 Move resolved-location prose out of Game.API** `[completed]`
- Remove story-name constants and story-specific `LocationId` branching from `Game.API.locationDescription`.
- Add a data-provided location description seam to `GameData`, for example:
  - `describeLocationFlavor :: GameState -> Location -> String`
- Keep `Game.API.describeLocation` responsible only for generic framing (time/location header, dialogue/notebook mode).

**10.2 Add story-level world-flavor composition in Game.Data** `[completed]`
- Implement composition of resolved-story location prose in `src/Game/Data/Stories.purs` (or a dedicated data-side description module), alongside existing dialogue/location option composition.
- Ensure closure text for Marina Smuggling, Mystery Smell, and Gnome Theft is authored in story/data modules, not API.

**10.3 Keep CLI as presentation-only client** `[pending]`
- Continue to avoid gameplay or story branching in `Main.purs`.
- Optional cleanup: extract repetitive CLI print labels to helper functions without moving any game rules into CLI.

**10.4 Add regression tests for architecture seam** `[completed]`
- Add tests in `test/Main.purs` using fixture `GameData` that verify `describeLocation` output changes via injected data behavior rather than hardcoded API story branches.
- Ensure tests still do not import production `Game.Data` modules.

---

#### Phase 11 — Daily Lead Inbox & Time Economy

This phase adds a newsroom-style day loop where the player runs a small local newspaper, reviews reader-submitted leads via email, and must publish at least one story per day for newspaper survival.

**11.1 Add in-day clock and day boundaries** `[completed]`
- Add `currentHour :: Int` and `currentMinute :: Int` to `GameState`.
- Define day-start and day-end constants (for example 08:00 start and 22:00 end).
- Add a pure helper to advance time and normalize overflow (`advanceTime :: Int -> GameState -> GameState`).
- Ensure all time behavior remains deterministic and testable via API transitions.

**11.2 Make core actions consume time** `[in progress]`
- Add time costs for key actions, applied in `Game.API.applyAction`:
  - movement
  - dialogue asks
  - investigation actions
  - story builder publish flow
- Keep costs data-driven where practical so balancing does not require large API rewrites.
- Update reply text to include concise time feedback when time advances (for example: `Time passes: +10m`).

**11.3 Add wait and coffee actions for pacing control** `[completed for baseline office/diner pacing flow]`
- Add `WaitAction Int` and `CoffeeBreakAction` to `OptionAction`.
- Surface these options at appropriate locations (office and diner by default).
- `WaitAction` advances time without other effects.
- `CoffeeBreakAction` restores insight by a bounded amount and advances time.
- Add guardrails (for example cooldown or diminishing returns) so coffee is useful but not abusable.

**11.4 Add Story of the Day inbox model** `[completed for baseline office inbox flow]`
- Add a `DailyLead` type with at least:
  - id/name
  - deadline
  - required dimensions threshold
  - minimum information score
  - optional bonus objective
- Add inbox state to `GameState` (for example `emailInbox :: Array DailyLead` and `activeDailyLead :: Maybe DailyLead`).
- Add an option to check newspaper email from office (and optionally by phone later).
- Expose active lead and inbox status in the main status line and/or notebook.

Future follow-up for 11.4:
- Add optional/dynamic inbox tip generation so some days contain one or more leads while other days remain empty.

**11.5 Add information score and publish gate** `[completed]`
- Add `informationScore :: Array Lead -> Number` in `Game.API` (0-100 scale).
- Gate publish for daily-lead stories unless minimum requirements are met:
  - minimum unique story dimensions (for example at least 3 of 5W)
  - minimum information score threshold
- Return deterministic guidance text when publish is blocked (what is missing and by how much).
- Add a daily survival rule: at least one published story per day, with deterministic penalty when missed.

**11.6 Add lead-strengthening action via insight spend** `[completed]`
- Add a lead-quality overlay state (for example `leadBoosts :: Array { leadId :: LeadId, boost :: Number }`).
- Add `BoostLeadAction LeadId Int` that spends insight to increase a lead's contribution to information score.
- Apply diminishing returns and a per-lead cap.
- Ensure boosts are transparent in story builder UI labels (for example `(+10 info)`).

**11.7 Daily lead resolution and newspaper survival consequences** `[completed for sleep-cycle outcomes]`
- Evaluate daily lead outcome at deadline and at sleep:
  - completed on time
  - completed late
  - not completed
- Apply deterministic consequences to credibility and newspaper health/survival feedback text.
- Apply deterministic consequence when no story is published that day (for example credibility and newspaper health reduction).
- Post daily lead outcomes to notice board/end-of-day report for narrative continuity.

**11.8 Tests for time economy and assignment flow** `[completed]`
- Add fixture-driven tests in `test/Main.purs` for:
  - action time costs and rollover behavior
  - wait/coffee effects
  - daily lead publish gate enforcement
  - lead boosting impact on information score
  - deadline resolution consequences
  - no-publication daily survival penalty
- Run `npm test --silent` and keep tests independent from production story modules.

#### Phase 11 Task Checklist

- [x] Add clock fields and deterministic time-advance helper in `Game.API`
- [x] Apply time costs to movement, dialogue, investigation, and publish actions
- [x] Add `WaitAction` and `CoffeeBreakAction` with balanced effects
- [x] Add `DailyLead` model and inbox state
- [x] Add office email-check option for passive story-tip review
- [x] Add information score calculation and daily lead publish gate
- [x] Add `BoostLeadAction` insight-to-information mechanic with caps
- [x] Add daily lead result handling plus no-publication survival penalty
- [x] Expose inbox/time status in CLI output
- [x] Add focused tests in `test/Main.purs`
- [x] Run `npm test --silent`
- [ ] Add optional/dynamic inbox tip generation so empty-inbox days and lead days both occur naturally
