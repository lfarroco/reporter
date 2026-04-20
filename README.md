# reporter

PureScript game API prototype for a local in-memory server.

Implemented scenario:

- Start location: house
- In house: `drink water`, `exit`
- In main street: `enter home`, `talk to dog`
- Dog response: `woof!`
- Notebook opens as its own menu with `people` and `stories`
- `stories` is currently empty

## Files

- `src/Game/API.purs`: state machine + command parser + text-mode handler
- `src/Main.purs`: small text-mode demo run
- `test/Main.purs`: system-level API tests using fixture `GameData`
- `spago.yaml`: PureScript package/workspace config

## Run

- Install tool dependencies: `npm install`
- Build: `npm run build`
- Run interactive CLI: `npx spago run`
- Test: `npm test`

## Model notes

- Locations now use a dedicated `Location` type with:
	- `name`
	- `connectsTo`
- Movement commands are validated via location connections.

## Testing policy

- Test behavior through `Game.API` with fixture/mocked `GameData` only.
- Do not import `Game.Data` or production story modules in tests.
- Test systems, not content text: verify transitions, options, and state changes.
- If a specific mechanic is hard to test without production wiring, extract it into a reusable pure seam first, then test that seam with fixtures.

## Next steps

- Add a real interactive terminal loop
- Add unit tests for state transitions and invalid command handling
- Grow map and NPC interaction model
