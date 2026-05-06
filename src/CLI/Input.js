import fs from "node:fs";

// Read a single character from stdin without requiring Enter.
// Puts the TTY into raw mode for the duration of the read.
export const readKey = () => {
	const isTTY = process.stdin.isTTY;
	const wasRaw = isTTY ? process.stdin.isRaw : false;

	if (isTTY) {
		process.stdin.setRawMode(true);
	}

	const buffer = Buffer.alloc(4); // enough for a UTF-8 char or ESC sequence
	let byte;

	while (true) {
		try {
			fs.readSync(0, buffer, 0, 1, null);
			byte = buffer[0];
			break;
		} catch (error) {
			if (error != null && error.code === "EAGAIN") {
				continue;
			}
			throw error;
		}
	}

	if (isTTY) {
		process.stdin.setRawMode(wasRaw);
	}

	// Ctrl-C (byte 3) – treat as quit
	if (byte === 3) {
		return "0";
	}

	return Buffer.from([byte]).toString("utf8");
};

export const promptLine = prompt => () => {
	fs.writeSync(1, prompt);

	const bytes = [];
	const buffer = Buffer.alloc(1);

	while (true) {
		let readCount = 0;

		try {
			readCount = fs.readSync(0, buffer, 0, 1, null);
		} catch (error) {
			// Some terminals expose stdin in non-blocking mode and can throw EAGAIN
			// when no byte is available yet. Keep waiting for input instead of crashing.
			if (error != null && error.code === "EAGAIN") {
				continue;
			}

			throw error;
		}

		if (readCount === 0) {
			break;
		}

		const byte = buffer[0];

		if (byte === 10) {
			break;
		}

		if (byte !== 13) {
			bytes.push(byte);
		}
	}

	return Buffer.from(bytes).toString("utf8");
};
