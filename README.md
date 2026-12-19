# Local Reporter

A PureScript investigative journalism text adventure, playable both in the terminal and as a static newsprint web app.

Explore a small town, interview locals across Day and Night schedules, spend Insight to uncover leads, and assemble accurate stories at your office typewriter.

## Play in the Browser (GitHub Pages)

The static web build lives in `docs/`:

- To preview locally:
  ```bash
  npm install
  npm run build:web
  python3 -m http.server 4173 --directory docs
  ```
  Then open `http://localhost:4173`.
- To publish on GitHub Pages: push this repository and set **Settings → Pages → Source** to **Deploy from a branch** → `master` (or `main`) → `/docs`.

## Play in the Terminal (CLI)

```bash
npm install
npx spago run
```

## Controls

- **Web**: click/tap options, press `1`–`9`, or use `w` / `s` (`Up` / `Down`) + `Enter`
- **CLI**: `w` / `s` or `Up` / `Down` to move, `Enter` or `1`–`9` to choose, `n` / `p` to page, `0` / `q` to quit

## How It Works

- **5 locations**: Player Office, Town Square, Sal's Diner, Memorial Park, and the Forest.
- **4 locals with Day/Night schedules**: Timmy, Sal, Mabel, and Bea.
- **2 investigations**:
  - **Mystery Smell** — trace the odor plaguing Town Square.
  - **Gnome Theft** — investigate the missing park gnomes (with 3 randomized culprit outcomes per playthrough).
- **Publish & Sleep**: Draft stories at your office typewriter covering the 5 W/H dimensions, publish to build credibility and source trust, and sleep to file the day's edition. Resolve both stories without losing your credibility to win.

## Development

```bash
npm run build
npm run build:web
npm test
```

## Architecture

- `src/Game/API.purs` & `src/Game/API/*`: pure state machine, scoring, clock, trust, notebook, and story builder.
- `src/Game/Data.purs` & `src/Game/Data/*`: locations, characters, and composable story modules (`src/Game/Data/Stories/*`).
- `src/Main.purs` & `src/CLI/*`: terminal UI client with single-keypress cursor navigation and dialogue modals.
- `src/Web/Bridge.purs` & `docs/*`: thin static web client bundled from `Game.API` + `Game.Data` via `spago bundle`.
- `test/Main.purs`: fixture-driven system tests decoupled from production story data.
