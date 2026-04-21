# Local Reporter — Long-Term Roadmap

This roadmap captures ideas beyond the short-term implementation plan in `plan.md`.
It is intentionally split by horizon so the team can ship in stable slices.

## Vision

Build a replayable newsroom simulation where each day has:
- a mandatory inbox lead to verify and publish,
- meaningful tradeoffs between deadlines and deeper investigation,
- and visible world consequences after publication.

## Horizon 1 (After Phase 11)

### H1.1 Daily Lead Variety Pack
Objective:
- Add 8-12 low-stakes inbox lead templates (car crash follow-up, pie contest, school board note, utility outage, fundraiser dispute).

Acceptance signals:
- At least 3 daily lead archetypes are represented (incident, event coverage, verification request).
- Each daily lead can be completed through at least 2 investigation paths.

### H1.2 Newspaper Health Feedback Loop
Objective:
- Introduce newspaper health feedback categories: speed, accuracy, completeness, and tone.

Acceptance signals:
- End-of-day report includes a newspaper performance grade.
- Performance grade modifies next-day inbox lead difficulty and/or deadline leniency.

### H1.3 Daily Lead-Side Story Tension
Objective:
- Ensure side stories compete for time with daily lead completion.

Acceptance signals:
- At least one side-story opportunity appears during most days.
- Choosing side stories can cause daily lead lateness if unmanaged.

## Horizon 2 (Medium-Term Depth)

### H2.1 Source Memory and Relationship Depth
Objective:
- Expand NPC relationship model from trust-only to a richer profile:
  - trust,
  - fear of exposure,
  - bias/allegiance,
  - willingness to go on record.

Acceptance signals:
- NPC responses differ based on prior publications.
- At least one source can become temporarily unavailable after harmful coverage.

### H2.2 Corroboration and Claim Strength
Objective:
- Add a claim-based verification layer where major claims require corroboration from independent source categories.

Acceptance signals:
- Publishing unsupported major claims applies stronger credibility penalties.
- Notebook/story builder surfaces which claims are under-supported.

### H2.3 Stronger Publish Consequences in World State
Objective:
- Make published stories alter schedules, dialogue branches, location flavor, and notice board chatter.

Acceptance signals:
- At least 3 world-state reactions are visible after each publish.
- Reactions persist for at least one in-game day.

## Horizon 3 (Replayability and Campaign)

### H3.1 Seeded Case Variants
Objective:
- Add controlled variability so the same storyline can run with different underlying truths, culprit roles, and clue placements.

Acceptance signals:
- Each major storyline has 2-3 authored variants.
- Variants are deterministic per run seed and testable.

### H3.2 Multi-Day Campaign Progression
Objective:
- Move from isolated days to a campaign arc with audience trust, paper reputation, and survival/growth tracks.

Acceptance signals:
- Campaign state persists across days.
- Player can both recover from mistakes and spiral from repeated bad reporting.

### H3.3 Beat Competition and External Pressure
Objective:
- Introduce competing paper pressure and public narrative momentum.

Acceptance signals:
- Missing a deadline can cause story-value decay.
- Fast but weak coverage competes against slower, high-confidence reporting.

## Stretch Ideas (Optional)

### S1 Reputation Dimensions
- Split credibility into `public trust`, `newspaper health`, and `source trust`.

### S2 Ethical Dilemmas
- Add choices around protecting sources versus publishing stronger evidence.

### S3 Special Daily Lead Events
- Election day, severe weather, festival weekend, or labor strike as unique day modifiers.

## Design Guardrails

- Keep gameplay logic in `Game.API`, and content in `Game.Data` story/location/character modules.
- Maintain deterministic, API-first transitions for all new systems.
- Keep tests fixture-based in `test/Main.purs`; do not couple to production story text.
- Add systems in small slices and tune with repeated text-mode playtests before larger content expansion.

## Backlog Parking Lot

- Photo metadata (angle, distance, timestamp quality) for richer evidence grading.
- Anonymous tip reliability classes.
- Multi-source quote conflict resolution UI in story builder.
- Weekly newspaper themes that bias inbox lead generation.
- Accessibility pass for dense text output (summaries, compact mode, color-safe cues).
