Game Design Document — MVP v3 (Local Reporter)
1. Overview
Working Title: Local Reporter
Genre: Top‑Down Narrative Simulation / Investigative Journalism
Core Fantasy:
You are a local journalist working a single story from the ground up. You walk the streets, track routines, snap photos, weigh conflicting evidence, and choose what to publish—truthful or not. Your credibility and relationships are on the line.

2. Core Gameplay Loop
Receive a Lead

The game begins with a vague tip posted on the Town Square Notice Board (e.g., "Noise complaint at the marina last night").

This gives the player a What and a When to start investigating.

Explore & Gather Information

Move your avatar through a compact top‑down world (inspired by Stardew Valley / classic Pokémon).

Interview NPCs at different times of day.

Observe locations, peek through fences, and use items (e.g., Camera) to document evidence.

All discoveries are recorded in your Notebook.

Build Understanding

Facts automatically update hypothesis confidence.

The player sees which theories are gaining or losing support in the Theories tab.

Compose Story

Return to your Office, sit at the typewriter, and select 2–4 facts to publish.

Optionally aim for Completeness (covering Who/What/When/Where/How) for extra rewards.

Publish & Face Consequences

Story is evaluated for Truthfulness and Coherence.

NPC trust adjusts.

If a story is significantly false, a Retraction appears on the Notice Board the next day, damaging Credibility.

Repeat or Game Over

Credibility reaches zero → fired (Game Over).

Successfully uncover the truth → career advances (Win state).

3. Core Systems (Abridged)
(See v2 for full details on Fact, Hypothesis, Notebook, and Evaluation systems. Only changes and additions are detailed below.)

3.1 Camera Item
Item Name: Reporter's Camera

Acquisition: Found in the Player's Office desk drawer at start.

Usage: Press the Action button while facing an interesting scene.

Result:

A new Fact is generated (Type: photo).

Reliability is high (0.9), but the photo may carry a "Restricted" tag if taken in a private area (e.g., peeking through the marina fence at night).

Photos appear in the Evidence Locker tab of the Notebook.

Risk: Taking restricted photos may be witnessed, lowering NPC trust. Publishing them may incur a small credibility penalty.

3.2 Retraction & Credibility System
Credibility Meter: 0.0 – 1.0. Starts at 0.8.

Retraction Trigger: If truth_score < 0.5, a retraction is printed the next day.

Retraction Effect:

Credibility -= 0.3

All NPC trust slightly decreases

Player receives a tip revealing the true state of the story (closure).

Game Over: Credibility reaches 0.0 → Player is fired.

4. World & Exploration Layer
4.1 Player Avatar & Movement
Top‑down, grid‑based movement (4 directions).

Collision with buildings, fences, and NPCs.

No stamina or running in MVP—deliberate pace reinforces investigative tone.

4.2 Time System
Two states: Day and Night.

Time advances only when the player Sleeps in their office bed.

NPC schedules and accessible areas change based on time of day.

4.3 Items
MVP Inventory: Exactly 3 items total.

Camera – generates photo facts.
Rusty Key – unlocks the Marina Warehouse (acquired from Dock Worker).
Press Pass – grants access to the Mayor's inner office.
No crafting, no equipment slots. Items are used directly from a simple list.

4.4 MVP Environments (4 Core + 1 Optional)
The entire game world consists of 3–4 interconnected screens. Each location is a self‑contained "room" that transitions at the screen edge.

1. Player's Office (Hub)
Purpose: Safe zone, progress tracking, time advancement.

Layout: One small room containing a desk (with typewriter), a bed, and a corkboard.

Interactions:

Desk: Opens the Story Builder (publish screen).

Corkboard: Opens the Notebook (Theories / People / Evidence tabs).

Bed: Toggles Day ↔ Night.

Vibe: Dim lamp light, stacks of papers. No camera use here—this is where you review photos, not take them.

2. Marina / Docks (Crime Scene)
Purpose: Primary source of facts related to the central mystery.

Layout:

Public Pier (Day): Open area where the Dock Worker NPC works.

Warehouse Gate: Locked at all times. Requires Rusty Key to enter.

Fence (Night): Player can peek through to see crates (Observation Fact) and take a low‑quality photo.

NPC Schedule:

Dock Worker: Day (Pier) / Night (Home or Diner).

Mayor: Afternoon (Inspection at the gate).

Camera Opportunity: "Crates at Night" through the fence—compelling but risky evidence.

3. Town Square (Connector)
Purpose: Central hub linking all other locations; source of leads and rumors.

Layout: A crossroads with a bench, a streetlamp, and a Public Notice Board.

Interactions:

Notice Board: Displays the initial Lead, retractions, and post‑publish reactions.

NPC Schedule: Characters may pass through during Day transitions.

Camera Opportunity: Catch the Mayor talking to a shadowy figure on the bench.

4. Mayor's Office / Town Hall (Authority)
Purpose: Official records and high‑stakes conversations.

Layout:

Front Desk: (Optional: a note or receptionist).

Inner Office: Requires Press Pass to enter. Contains a Ledger (Document Fact) and the Mayor NPC.

NPC Schedule:

Mayor: Morning (Office) / Afternoon (Marina) / Night (Home – inaccessible).

Camera Opportunity: A photo of the open ledger showing suspicious payments.

5. (Optional Stretch) The Local Diner
Purpose: Social hub for off‑duty conversations and false leads.

Include only if core 4 locations are complete and polished.

NPC Schedule: Dock Worker (Night) – more talkative here.

Risk: Rumors heard here may be intentional red herrings that test the player's integrity.

4.5 World Map (Abstract)
text
         [ MARINA / DOCKS ]
                |
                | (Path)
                |
[ MAYOR OFFICE ] -- [ TOWN SQUARE ] -- [ PLAYER OFFICE ]
                              |
                              | (Path)
                              |
                    (Edge of Town / Diner)
5. Player Choice Philosophy
The player is not forced to act truthfully. They can:

Pursue the truth methodically.

Publish sensational but coherent lies.

Follow false leads and face the consequences.

The game tracks what you believe vs. what you publish vs. what is true.

6. Design Goals
Enable emergent narrative through scheduling and trust systems.

Support multiple valid playstyles (honest, sensationalist, manipulated).

Create meaningful consequences via retractions and game‑over state.

Leverage top‑down exploration to make discovery feel personal and memorable.

Prioritize clarity and readability in the notebook UI.

7. MVP Scope Summary
Content Limits
1 story ("The Marina Mystery")

3 characters (Dock Worker, Mayor, possibly Receptionist)

2 time slots (Day / Night)

3 items (Camera, Rusty Key, Press Pass)

8–12 facts (including 1–2 false leads)

2–3 hypotheses

4 core environments (Office, Marina, Square, Mayor Office)

Required Features
Top‑down avatar movement and collision

Day/Night time system (sleep to advance)

Fact discovery (talk, observe, photograph)

Camera item with photo‑fact generation

Hypothesis confidence system

Notebook UI (three tabs: Theories, People, Evidence)

Story builder (fact selection)

Truth, Coherence, and Completeness evaluation

Retraction event and Credibility meter

NPC reaction system with schedule‑based availability

8. Development Strategy: Headless Text Mode
Before implementing graphics, a headless text interface will be built to test and balance the core simulation.

Goal: Validate all game logic, dialogue flow, and evaluation formulas without the overhead of art or movement code.

Implementation: A simple console application that accepts structured commands (e.g., go marina, talk "Dock Worker", publish fact_1 fact_3, sleep).

Benefits:

Rapid iteration on narrative and balancing.

Easy simulation of multiple playthroughs for tuning.

Can be used with LLM‑based test agents to uncover narrative dead‑ends.

Note: The text mode is not a player‑facing feature. It is a development tool to ensure the simulation is solid before adding the visual layer.

9. Future Extensions (Post‑MVP)
Full 3‑slot daily schedules (Morning / Afternoon / Night)

Multiple interconnected stories

Reputation archetypes (Muckraker, Lapdog, Watchdog)

Source credibility ratings

Time pressure / deadlines

Player‑created hypothesis system

Larger town map with additional interiors

10. Implementation Notes
Start with the headless text mode. Verify the Fact → Hypothesis → Publish loop works flawlessly.

Build the Notebook UI next. Even in text mode, the notebook data structure should be identical to the final game.

Hardcode one story with clear ground truth for testing.

Use simple JSON for all facts, characters, and hypotheses.

Keep the world small. Three screens is enough to test exploration without drowning in tilemap work.