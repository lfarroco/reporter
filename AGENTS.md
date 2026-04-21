# AGENTS Guide for Local Reporter

This file is an onboarding guide for AI coding agents working in this repository.

## Project Snapshot

Local Reporter is a PureScript, text-mode simulation of an investigative journalism game.
The architecture is intentionally split so game logic stays pure and UI clients stay thin.

- Pure game engine: src/Game/API.purs
- Content and wiring: src/Game/Data.purs and src/Game/Data/*
- CLI client: src/Main.purs
- Test suite: test/Main.purs
- Plan and progress tracking: plan.md
- Design intent: design_doc.md

## Core Architecture

Use this rule for almost every change:

1. Put gameplay behavior in Game.API first.
2. Put story/world content in Game.Data modules.
3. Keep Main as a simple renderer/input loop.
4. Update tests in test/Main.purs for new behaviors.
5. Update plan.md status markers when a planned slice is completed.

Architecture boundary rule:

- Game.API exists for the game logic, not for platform specific behavior (cli, web rendering) or game data (storyline prose, dialogue text, etc). It should provide data to other systems, not contain story-specific content or presentation logic.
- Story-authored text, resolved-story location flavor, and other content variants belong in Game.Data, usually in `src/Game/Data/Stories/*` and composed through `src/Game/Data/Stories.purs`.
- Main should only render what the API/data layer provides; do not move branching story presentation into the CLI.

### Important Current State

The game currently includes:

- Day and night cycle toggled by sleep
- Location movement with connectivity checks (7 locations: Player Office, Town Square, Marina, Marina Warehouse, Mayor Office, Sal's Diner, Memorial Park)
- Dialogue and NPC schedules (5 NPCs: Dock Worker, Mayor, Sal, Mabel, Timmy)
- Trust system per NPC
- Lead discovery and evidence tracking (16 leads across 3 storylines)
- Inventory and item-gated areas
- Story builder with truth, coherence, completeness
- Publish consequences affecting trust and credibility
- Retraction flow triggered by low-truth publish and applied on next sleep
- Town Square notice board action with initial leads and retraction posting
- Three storylines: Marina Smuggling, Mystery Smell, Gnome Theft

## Repository Map

- src/Game/API.purs: all state types, actions, transitions, score calculations, and generic framing helpers; avoid story-specific authored prose here
- src/Game/Data.purs: aggregator for data providers
- src/Game/Data/Stories.purs: story compositor, story registry, aggregate leads/hypothesis lookup, and composed story-owned location flavor
- src/Game/Data/Stories/*: one file per storyline owning hypotheses, leads, dialogue branches, location contributions, location description variants, and notice board leads
- src/Game/Data/Locations.purs: base location-option routing
- src/Game/Data/Locations/*: individual location records plus base navigation options
- src/Game/Data/Characters.purs: NPC presence and base dialogue routing
- src/Game/Data/Characters/*: dialogue records, schedules, and root-level conversation hooks
- src/Game/Data/Leads.purs: thin compatibility aggregator over story-owned leads
- src/Game/Data/Hypotheses.purs: thin compatibility aggregator over story-owned hypotheses
- src/Game/Data/Items.purs: item IDs and names
- test/Main.purs: scenario-level API tests using isolated fixture data

## Commands

From repository root:

- Install deps: npm install
- Build: npm run build
- Test: npm test --silent
- Run CLI: npx spago run

If spago is not installed globally, npm scripts are preferred because they use local dev dependencies.

## Agent Workflow

When implementing a feature:

1. Read plan.md and pick the next pending item.
2. Inspect API action flow and data providers before editing.
3. Implement minimal, focused changes.
4. Add or update tests in test/Main.purs.
5. Run npm test --silent.
6. Update plan.md status tags for completed slices.
7. Keep compatibility with existing option ordering unless intentionally changed.

## Testing Conventions

The tests use fixture GameData in test/Main.purs rather than production content.
That is intentional and should be preserved.

Hard rule: tests in `test/Main.purs` must not import `Game.Data` or any production story/location/dialogue modules.
Only test through `Game.API` with mocked `GameData` fixtures.

Primary rule: test systems, not data.
Use fake fixture data to verify state transitions and option/action outcomes, not to lock tests to production story text.

Benefits:

- Stable tests while production dialogue text evolves
- Fast coverage of behavior in Game.API
- Easier setup for edge cases

When adding new state fields to GameState, ensure tests still compile by constructing state via createInitialState or by preserving fields through transitions.

If production content changes, prefer updating fixtures only when behavior coverage requires it.
Do not rewrite system tests to mirror production dialogue trees.

If a mechanic is currently only expressible through production content wiring, extract that mechanic into a reusable pure function/system seam first, then test it with fixture data.
Do not add production-data-coupled assertions as a shortcut.

## Maintaining This Guide

Agents are free to update AGENTS.md whenever the codebase conventions, workflow, or architecture evolve.
Prefer small, concrete updates that keep this guide aligned with current project reality.

## Common Pitfalls

- Option index drift: adding a new location option can shift many test expectations.
- Floating-point equality: Number comparisons may need exact literals that include precision artifacts.
- Transition field preservation: when building a full record in a transition, carry all GameState fields forward.
- Content versus logic boundary: avoid hardcoding story content in Main.
- Story flavor boundary: avoid hardcoding resolved-story prose or authored location text in Game.API; expose a data seam and keep the authored text in Game.Data.

## Current Plan Status Highlights

Based on plan.md:

- Phase 8 is completed.
- Phase 9 is completed.
- Story content now lives in `src/Game/Data/Stories/*` and is composed through `src/Game/Data/Stories.purs`.

A good next implementation target is Phase 7.2 playtesting and balancing, followed by any edge-case tuning from Phase 7.3.

## Definition of Done for a Change

A change is done when all of the following are true:

- Gameplay behavior exists in Game.API and is reachable through options
- Data content is in Game.Data modules, not scattered in clients
- Story-specific prose and location flavor live in Game.Data/story modules rather than Game.API
- test/Main.purs includes coverage for new behavior and edge cases
- npm test --silent passes
- plan.md progress markers are updated

## Style and Scope Guidance

- Prefer small, readable helper functions in Game.API over deeply nested case branches.
- Keep text replies deterministic when possible so tests remain stable.
- Use additive changes that preserve existing public function names unless refactor is required.
- Avoid introducing new files unless there is clear modular benefit.
- To add a new storyline, create a file in `src/Game/Data/Stories/`, export a `StoryContribution`, and register it in `src/Game/Data/Stories.purs`.
