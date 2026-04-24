import ansiEscapes from "ansi-escapes";
import fs from "node:fs";

export const renderScreen = frame => () => {
	fs.writeSync(1, ansiEscapes.clearTerminal + ansiEscapes.cursorTo(0, 0) + frame);
};